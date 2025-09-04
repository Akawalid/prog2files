type z = Z
type 'a s = S of 'a

type ('a, 'n) nlist =
  | [] : ('a, z) nlist
  | ( :: ) : 'a * ('a, 'n) nlist -> ('a, 'n s) nlist

let a_nlist : (int, z s s s) nlist = [ 1; 2; 3 ]

(* === Exercice 12 === *)
let rec length : type a n. (a, n) nlist -> n = fun _ -> failwith "TODO"

(* let%test "nlist length" =
  let l = [ 3; 4; 5; 6 ] in
  length l = S (S (S (S Z))) *)

(* === Exercice 13 === *)
type (_, _, _) sum =
  | SumZ : (z, 'a, 'a) sum
  | SumS : ('a, 'b, 'c) sum -> ('a s, 'b, 'c s) sum

(* let proof_3_plus_2 : (z s s s, z s s, z s s s s s) sum = ... *)

(* === Exercice 14 === *)
let rec append : type a n m k.
    (n, m, k) sum -> (a, n) nlist -> (a, m) nlist -> (a, k) nlist =
 fun _ _ _ -> failwith "TODO"

(* let%test "append with proof" =
   let l1 = [ 1; 2; 3 ] in
   let l2 = [ 4; 5 ] in
   let result = append proof_3_plus_2 l1 l2 in
   result = [ 1; 2; 3; 4; 5 ] *)

(* === Exercice 15 === *)
(* Remplacer `|` par la définition de eappend *)
type (_, _, _) eappend = |

(* === Exercice 16 === *)
let rec append' : type a n m. (a, n) nlist -> (a, m) nlist -> (a, n, m) eappend
    =
 fun _ _ -> failwith "TODO"

(* let%test "append without proof" =
   let l1 = [ 1; 2; 3 ] in
   let l2 = [ 4; 5 ] in
   let result = append' l1 l2 in
   result = EAppend (proof_3_plus_2, [ 1; 2; 3; 4; 5 ]) *)

(* === Exercice 17 === *)
let rec sum_swap : type n m k. (n, m s, k) sum -> (n s, m, k) sum =
 fun _ -> failwith "TODO"

(* === Exercice 18 === *)
let rec rev_append : type a n m.
    (a, n) nlist -> (a, m) nlist -> (a, n, m) eappend =
 fun _ _ -> failwith "TODO"

(* let%test "reverse append" =
   let l1 = [ 1; 2; 3 ] in
   let l2 = [ 4; 5 ] in
   let result = rev_append l1 l2 in
   result = EAppend (proof_3_plus_2, [ 3; 2; 1; 4; 5 ]) *)

(* === Exercice 19 === *)
type ('a, 'b) eq = Eq : ('a, 'a) eq

let rec sum_0_r : type n k. (n, z, k) sum -> (n, k) eq =
 fun _ -> failwith "TODO"

(* === Exercice 20 === *)
let rev : type a n. (a, n) nlist -> (a, n) nlist = fun _ -> failwith "TODO"

(* let%test "reverse" = rev [ 1; 2; 3; 4; 5 ] = [ 5; 4; 3; 2; 1 ] *)
