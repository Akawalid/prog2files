module type PARRAY = sig
  type 'a t (* le type du tableau *)

  (* [make n x] renvoie un tableau de taille [n]
     initialisé avec la valeur [x] *)
  val make : int -> 'a -> 'a t

  (* [get a n] renvoie la valeur à indice [n] du tableau [a] *)
  val get : 'a t -> int -> 'a

  (* [set a n x] renvoie un nouveau tableau mettant à jour [a]
     avec la valeur [x] à l'indice [n] *)
  val set : 'a t -> int -> 'a -> 'a t
end

(* ======================== *)
(* ===== Tableau naïf ===== *)
(* ======================== *)

module NaiveArray : PARRAY = struct
  type 'a t = 'a array

  let make len def = Array.make len def
  let get a i = a.(i)
  let set a i v = Array.init (Array.length a) (fun id -> if id = i then v else a.(i))
end

(* ==================================== *)
(* ===== Tableaux persistants (1) ===== *)
(* ==================================== *)

module FuncArray1 : PARRAY = struct
  type 'a t = 'a data ref
  and 'a data = Arr of 'a array | Diff of int * 'a * 'a t
  let make n v = ref (Arr (Array.make n v))
  let rec get a i = match !a with 
      Arr a -> a.(i) 
    | Diff (cle, valeur, b) -> if cle = i -> valeur else get b i 

  let set a i v = ref (Diff(i, v, a))
    
end

(* ====================== *)
(* ===== Reracinage ===== *)
(* ====================== *)

module FuncArray2 = struct
  type 'a t = 'a data ref
  and 'a data = Arr of 'a array | Diff of int * 'a * 'a t

  let make n v = ref (Arr (Array.make n v))

  let reroot a = failwith "todo"

  let get a i = 
    a := !(reroot a);
    let rec get2 a = 
      match !a with 
      Arr a -> a.(i) 
    | Diff (cle, valeur, b) -> if cle = i -> valeur else get2 b i 
    in
    get2 a
    

  let set a i v = 
    a := !(reroot a);
    failwith "error"
end

(* ==================== *)
(* ===== n-reines ===== *)
(* ==================== *)

module A = FuncArray2

type board = bool A.t

let pos n r c = (r * n) + c

exception Inconsistent

(* [is_consistent board n (r, c)] teste si il est possible, dans l'échiquier
   [board] de taille [n]*[n], de placer une reine à la position [(r, c)] *)
let is_consistent board n (r, c) =
  try
    (* print_board board n; *)
    (* check row *)
    for i = 0 to n - 1 do
      if i <> c && A.get board (pos n r i) then raise Inconsistent
    done;
    (* check col *)
    for i = 0 to n - 1 do
      if i <> r && A.get board (pos n i c) then raise Inconsistent
    done;
    (* check diagonals *)
    for i = 0 to n - 1 do
      (* upper left diag *)
      if i <> 0 && r - i >= 0 && c - i >= 0 && A.get board (pos n (r - i) (c - i)) then
        raise Inconsistent;
      (* upper right diag *)
      if i <> 0 && r - i >= 0 && c + i < n && A.get board (pos n (r - i) (c + i)) then
        raise Inconsistent;
      (* lower left diag *)
      if i <> 0 && r + i < n && c - i >= 0 && A.get board (pos n (r + i) (c - i)) then
        raise Inconsistent;
      (* lower right diag *)
      if i <> 0 && r + i < n && c + i < n && A.get board (pos n (r + i) (c + i)) then
        raise Inconsistent
    done;
    true
  with Inconsistent -> false

exception Success of board

let rec nqueens_inner board n col = 

let nqueens n =
  try
    nqueens_inner (A.make (n * n) false) n 0;
    false
  with Success board -> true
