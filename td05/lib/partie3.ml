open Onotty

(* Exercice 9 *)

let btn = new button "Num. clics: 0"
let txf = new textfield 15
let txa = new textarea 15 7

(* Exercice 10 *)

let count = ref 0;;

btn#register_mouse_listener (fun _ ->
    incr count;
    btn#set_label ("Num. clics: " ^ string_of_int !count))

(* Exercice 11 *)

class colored_button label =
  object
    inherit button label as super
    val mutable border_color = Notty.A.empty
    method set_color color = border_color <- color
    method! draw () = outline border_color (super#draw ())
  end

let btn2 = new colored_button "Num. clics: 0"
let count2 = ref 0;;

btn2#register_mouse_listener (fun _ ->
    incr count2;
    if !count2 = 1 then btn2#set_color Notty.A.(fg red);
    btn2#set_label ("Num. clics: " ^ string_of_int !count2));

(* Exercice 12 *)
txf#register_key_listener (fun k ->
    match k with
    | `Backspace, _ ->
        txa#add_line (txf#get_string ());
        txf#clear ()
    | _ -> ());

(* Exercice 13 *)
(* Pas la peine de crÃ©er une nouvelle classe *)
txf#register_mouse_listener (fun _ -> txf#clear ())

(* Main *)
let main () =
  window [ (btn :> widget); (btn2 :> widget); (txf :> widget); (txa :> widget) ]

let () = Lwt_main.run (main ())
