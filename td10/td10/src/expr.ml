open Parsing.Parsing2
open Regexp

(* === Exercice 9 === *)

let digit : int t =
  read >>= fun c ->
  if c >= '0' && c <= '9' then return (int_of_char c - int_of_char '0')
  else zero

let rec expr () : int t =
  digit >>= fun i ->
  choice
    ( char '+' >>= fun _ ->
      expr () >>= fun j -> return (i + j) )
    (return i)
(*    
  Exercice 10:
  Cela causera un bouclage infini, car expr ne consomme aucune entrée
*)

(* === TESTS === *)

let%test "just number" =
  let parser = expr () in
  List.exists
    (fun (remain, result) -> remain = [] && result = 4)
    (run parser [ '4' ])

let%test "addition" =
  let parser = expr () in
  List.exists
    (fun (remain, result) -> remain = [] && result = 5)
    (run parser [ '2'; '+'; '3' ])

let%test "additions" =
  let parser = expr () in
  List.exists
    (fun (remain, result) -> remain = [] && result = 10)
    (run parser [ '2'; '+'; '3'; '+'; '5'; '+'; '0' ])
