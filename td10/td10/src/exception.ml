open Monad

module type EXN = sig
  include MONAD

  val throw : exn -> 'a t
  val try_with : 'a t -> (exn -> 'a t) -> 'a t
  val run : 'a t -> 'a option
  (* renvoie None dans le cas d'une exception non rattrapée *)
end

module Exn : EXN = struct
  type 'a t = Val of 'a | Exn of exn

  let return x = Val x
  let ( >>= ) c f = match c with Val v -> f v | Exn e -> Exn e
  let throw e = Exn e
  let try_with c handle = match c with Exn e -> handle e | _ -> c
  let run = function Exn _ -> None | Val v -> Some v
end

(* === TESTS === *)

let%test_module "Exceptions" =
  (module struct
    open Exn

    let bool_check b = if b then return () else throw (Failure "check")

    let m =
      try_with (throw (Failure "normal")) (fun _ ->
          try_with (return 42) (fun _ -> throw (Failure "pas normal")))

    let%test "check m correct" = run m = Some 42

    let%test "throws" =
      run (throw (Failure "error") >>= fun () -> return 42) = None

    let%test "boolean" =
      run (bool_check true >>= fun () -> throw (Failure "error")) = None

    let%test "add numbers" =
      run
        ( m >>= fun x ->
          return 1 >>= fun y -> return (x + y) )
      = Some 43
  end)
