(* === Exercice 1 === *)

type some_list = SomeList : 'a list -> some_list

let some_rev (l : some_list) : some_list =
  match l with
  | SomeList [] -> SomeList []
  | SomeList l -> SomeList (List.rev l)

let%test "some_list" =
  let l = SomeList [ 1; 2; 3 ] in
  let rev_l = some_rev l in
  rev_l = SomeList [ 3; 2; 1 ]

(* === Exercice 2 === *)
(*2.1. Dyn représent tout tyoe qui peut etre construit avec OCaml*)
type dyn = Dyn : 'a -> dyn

(*2.2. Oui*)
type polymorphic_list = dyn list

let () =
  let _ = [ Dyn "foo"; Dyn 0; Dyn 'c' ] in
  ()

(*2.3.*)
(* === Exercice 3 === *)

(* type printable = ... *)

(* let print (p : printable) : string = failwith "TODO" *)
(* let int_to_printable (i : int) : printable = failwith "TODO" *)
(* let string_to_printable (s : string) : printable = failwith "TODO" *)

(* let%test "printable" =
   let p1 = int_to_printable 5 in
   let p2 = int_to_printable 42 in
   let p3 = string_to_printable "hello" in
   print p1 = "5" && print p2 = "42" && print p3 = "hello" *)

(* === Exercice 4 === *)
type (_, _) eq = Eq : ('a, 'a) eq

(* let convert : type a b. (a, b) eq -> a -> b = ... *)

(* === Exercice 5 === *)
(* let convert_list ... *)

(* === Exercice 6 === *)
let convert_temoin_list : type a b. (a list, b list) eq -> (a, b) eq =
 fun _ -> failwith "TODO: est-ce possible ?"

(* === Exercice 7 === *)
type _ t = Int : int -> int t | Bool : bool -> bool t
type _ ty = IntTy : int ty | BoolTy : bool ty

(* === Exercice 8 === *)
(* let default  ... *)
(* let gettype  ... *)
(* let iseqty  ... *)

(* let%test "default int" = default IntTy = 0
   let%test "default bool" = default BoolTy = false
   let%test "type of int" = gettype (Int 1) = IntTy
   let%test "type of bool" = gettype (Bool true) = BoolTy
   let%test "int = int" = Option.is_some (iseqty IntTy IntTy)
   let%test "bool = bool" = Option.is_some (iseqty BoolTy BoolTy)
   let%test "bool != int" = Option.is_none (iseqty BoolTy IntTy)
   let%test "int != bool" = Option.is_none (iseqty IntTy BoolTy) *)
