open Monad

(* Exercice 12 *)
module SelectMonad : MONAD with type 'a t = ('a -> bool) -> 'a option = struct
  type 'a t = ('a -> bool) -> 'a option

  let return (_ : 'a) : 'a t = failwith "TODO!"

  (*Cette fonction est non triviale; on pourra s'aider d'une fonction [choose : 'a -> 'b option] définie dans le contexte de la cloture*)
  let ( >>= ) (_ : 'a t) (_ : 'a -> 'b t) : 'b t = failwith "TODO!"
end

(* Exercice 13 *)

(**select an element in a list, returns None if none satisfy the selection
   function *)
let rec element_select (_ : 'a list) : 'a SelectMonad.t = failwith "TODO!"

(* Exercice 14 *)

(**select a permutation in a list*)
let rec permutation_select (_ : 'a list) : 'a list SelectMonad.t =
  failwith "TODO!"

(*functions used to check if a board is valid*)
(*it is important that the validation function returns false as fast as possible*)
let for_all_i f =
  let rec aux i = function [] -> true | x :: q -> f i x && aux (i + 1) q in
  aux 0

let rec valid_board = function
  | [] -> true
  | x :: q ->
      for_all_i (fun i y -> x != y && abs (x - y) != i + 1) q && valid_board q

(* let%test "select_queens" = *)
(*   let select n = List.init n (fun i -> i + 1) |> permutation_select in *)
(*   let is_valid n = *)
(*     match (select n) valid_board with *)
(*     | Some b -> n >= 4 && valid_board b *)
(*     | None -> n <= 3 *)
(*   in *)
(*   List.init 8 (fun i -> i + 2) |> List.for_all is_valid *)
