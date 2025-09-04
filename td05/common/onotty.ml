open Lwt.Infix
open Notty
open Notty.Infix
open Notty.Unescape
open Notty_lwt

class virtual widget =
  object
    val mutable key_listener = []
    val mutable mouse_listener = []
    method virtual draw : unit -> image
    method _on_mouse_event mouse = List.iter (fun o -> o mouse) mouse_listener
    method _on_keydown (k : key) = List.iter (fun o -> o k) key_listener

    method register_mouse_listener (cb : mouse -> unit) : unit =
      mouse_listener <- cb :: mouse_listener

    method register_key_listener (cb : key -> unit) : unit =
      key_listener <- cb :: key_listener
  end

class button label =
  object
    inherit widget
    val mutable text : string = label
    method set_label s = text <- s

    method draw () =
      let w = String.length text in
      let h = List.length (String.split_on_char '\n' text) in
      I.pad ~l:1 ~r:1 ~b:1 ~t:1 (I.string A.(fg black ++ bg white) text)
      </> I.char A.(bg white) ' ' (w + 2) (h + 2)
  end

let grid xxs = xxs |> List.map I.hcat |> I.vcat

let outline attr t =
  let w, h = (I.width t + 2, I.height t + 2) in
  let chr x = I.uchar attr x 1 1
  and hbar = I.uchar attr (Uchar.of_int 0x2500) (w - 2) 1
  and vbar = I.uchar attr (Uchar.of_int 0x2502) 1 (h - 2) in
  let a, b, c, d =
    ( chr (Uchar.of_int 0x256d),
      chr (Uchar.of_int 0x256e),
      chr (Uchar.of_int 0x256f),
      chr (Uchar.of_int 0x2570) )
  in
  let out =
    grid [ [ a; hbar; b ]; [ vbar; I.void (w - 2) 1; vbar ]; [ d; hbar; c ] ]
  in
  out </> I.pad ~l:1 ~t:1 t

class textfield width =
  object
    inherit widget as super
    val mutable text : string = ""

    method! _on_keydown k =
      (match k with
      | `ASCII c, [] -> text <- text ^ String.make 1 c
      | `Backspace, [] ->
          let l = String.length text in
          if l = 0 then () else text <- String.sub text 0 (l - 1)
      | _ -> ());
      super#_on_keydown k

    method get_string () : string = text
    method clear () = text <- ""

    method draw () =
      let inner = I.void width 1 </> I.string A.(fg white) text in
      outline A.(fg lightred) inner
  end

class textarea width height =
  object
    inherit widget
    val mutable lines : string list = []
    method add_line s = lines <- lines @ [ s ]

    method draw () =
      let inner =
        I.void width height
        </> I.vsnap ~align:`Bottom height
              (I.vcat (List.map (I.string A.(fg white)) lines))
      in
      outline A.(fg lightgreen) inner
  end

let render (widgets : widget list) : image list =
  List.map (fun x -> x#draw ()) widgets

let timer () = Lwt_unix.sleep 0.1 >|= fun () -> `Timer

let event term =
  Lwt_stream.get (Term.events term) >|= function
  | Some ((`Resize _ | #Unescape.event) as x) -> x
  | None -> `End

let find_tgt widgets imgs (x, y) =
  let rec go widgets imgs used_x =
    match (widgets, imgs) with
    | w :: idgets, i :: mgs ->
        if used_x <= x && x < used_x + I.width i && y < I.height i then Some w
        else go idgets mgs (used_x + I.width i)
    | [], [] -> None
    | _, _ -> assert false
  in
  go widgets imgs 0

let rec loop term (e, t) dim widgets (prev_frame : image list) =
  e <?> t >>= function
  | `End | `Key (`Escape, []) -> Lwt.return_unit
  | `Timer ->
      let frame = render widgets in
      Term.image term (I.hcat frame) >>= fun () ->
      loop term (e, timer ()) dim widgets frame
  | `Mouse ((_, coord, _) as mouse) ->
      (match find_tgt widgets prev_frame coord with
      | Some w -> w#_on_mouse_event mouse
      | None -> ());
      loop term (event term, t) dim widgets prev_frame
  | `Key k ->
      List.iter (fun w -> w#_on_keydown k) widgets;
      loop term (event term, t) dim widgets prev_frame
  | `Resize dim ->
      let frame = render widgets in
      Term.image term (I.hcat frame) >>= fun () ->
      loop term (event term, t) dim widgets frame
  | _ -> loop term (event term, t) dim widgets prev_frame

let window (widgets : widget list) =
  let tc = Unix.(tcgetattr stdin) in
  Unix.(tcsetattr stdin TCSANOW { tc with c_isig = false });
  let term = Term.create () in
  let size = Term.size term in
  loop term (event term, timer ()) size widgets (render widgets)
