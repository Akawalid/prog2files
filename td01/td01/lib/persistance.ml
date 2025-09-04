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
  let get a i = 
    (*les exceptions seront gérées par Array*)
    a.(i)
  let set a i v = 
    if i < 0 || i >= Array.length a then raise (Invalid_argument "index out of bounds")
    else Array.init (Array.length a) (fun idx -> if idx = i then v else a.(i))
end

(* ==================================== *)
(* ===== Tableaux persistants (1) ===== *)
(* ==================================== *)

(*  
On a défini `'a t` comme une référence, car toutes les versions du tableau doivent pointer vers le même bloc  
mémoire contenant la structure. Sinon, on risque d'avoir des tableaux pointant vers d'anciennes structures  
de `a`. Par exemple, si l'on fait :  

  let arr = make 5 0  
  let arr2 = set arr 0 2  
  (* arr2 = [2 0 0 0 0], mais arr pointe toujours vers l'ancienne version *)  

  let arr3 = set arr2 1 2  
  (* arr3 = [2 2 0 0 0], arr2 pointe vers la version précédente, et arr reste inchangé *)  

  Le problème est que la variable `arr` pointe vers l'ancienne version du tableau et non vers la plus récente.  
  Ainsi, elle n'est pas à jour.  

  En revanche, si l'on utilise des références, ce problème disparaît, car la mémoire sera partagée entre les  
  différentes variables `arr_i`.  
*)  

(*
L'un des invariants de la structure FuncArray1 est :
La dernière version du tableau persistant doit pointer vers Arr,
pour optimiser les accès à la dernière version.

Il y a plusieurs manières de l'implémenter, mais il n'y en a qu'une seule en termes de classe d'équivalence
entre programmes qui respecte l'invariant, et qui est la suivante :

Supposons qu'on a le programme suivant :
arr = [2; 4; 1]
arr2 = set arr 0 0;
arr3 = set arr2 1 8
Notre structure sera la suivante :  
[2; 8; 1] <- arr3 <- (1, 4) - arr2 <- (0, 2) - arr1  

Si on rebranche d'une même version deux fois, par exemple si on rajoute cela :  
arr4 = set arr 0 9  

On retrouve de petites complications pour insérer arr4 en tête de liste.  
Ce qu'on peut faire pour respecter l'invariant (arr4 pointe vers [9; 4; 1]) est d'inverser la liste  
à partir de la version arr1 (la version modifiée dans le cas général) et d'insérer arr4 à la queue de  
la liste, donc la structure devient :  

[9; 4; 1]  arr3 -(1, 8)-> arr2 -(0, 0)-> arr1 -(0, 2)-> arr4 ->  
   ^                                                            |  
   |   <-                                                     <-  
*)

module FuncArray1 : PARRAY = struct
  type 'a t = 'a data ref
  and 'a data = Arr of 'a array | Diff of int * 'a * 'a t
  (*
    l'invariant minimale de la structure
    Invariant{
      forall a: forall i': int. 
        a = Diff(i, v, a') -> (i'=i -> get a i = v) Or (get a i = get i a')
      /\
      foral i, v: int. i in [[0..n]] -> 
      forall a', a, a'': a=set i a'' -> depth a' > depth a
    }
  *)
  let make n v = ref (Arr (Array.make n v))
  let get a i = 
    let rec loop_through = function 
      Arr a -> a.(i) (*Index out of bounds error are handled automatically*)
    | Diff (idx, burriedV, _) when idx = i -> burriedV 
    | Diff (_, _, next) -> loop_through !next
    in
    loop_through !a

  let set a i v = 
    let ret_node = ref (Arr [||]) in
    let rec explore_and_inverse a' preva' =
      match !a', preva' with
      | Diff(_, _, a''), None -> 
        explore_and_inverse a'' (Some a');
        (match !ret_node with 
        Arr arr -> 
          a' := Diff(i, arr.(i), ret_node);
          arr.(i) <- v
        | _ -> failwith "error")

      | Arr arr, None ->
        ret_node := !a';
        a := Diff(i, arr.(i), ret_node);
        arr.(i) <- v

      | Arr arr, Some preva' -> 
        ret_node := !a';
        (match !preva' with 
          Diff (i, v, _) -> 
            a' := Diff(i, arr.(i), preva');
            arr.(i) <- v;
          | _ -> failwith "error")

      | Diff (_, _, a''), Some preva'  -> 
        explore_and_inverse a'' (Some a');
        (match !ret_node, !preva' with 
          Arr arr, Diff(i, v, _) ->
            a' := Diff(i, arr.(i), preva');
            arr.(i) <- v;
          | _ -> failwith "error")
      
    in
    explore_and_inverse a None;
    ret_node
    
end

(*
Apparament le re-racinage est très semblable au tables à la version 1
sauf que dans la version 1, on l'applique sauf sur le set, et est intégré directement dans la fonction.
*)

(* ====================== *)
(* ===== Reracinage ===== *)
(* ====================== *)

module FuncArray2 = struct
  type 'a t = 'a data ref
  and 'a data = Arr of 'a array | Diff of int * 'a * 'a t
    (*
    l'invariant minimale de la structure
    Invariant{
      forall a: forall i': int. 
        a = Diff(i, v, a') -> (i'=i -> get a i = v) Or (get a i = get i a')
      /\
      forall a' a: newest a -> depth a' > depth a
    }
  *)
  let make n v = ref (Arr (Array.make n v))

  let reroot a = 
    let ret_node = ref (Arr [||]) in
    let rec explore_and_inverse a' preva' =
      match !a', preva' with
      | Diff(_, _, a''), None -> explore_and_inverse a'' (Some a');
      | Arr _, None -> ret_node := !a';
      | Arr arr, Some preva' -> 
        ret_node := !a';
        (match !preva' with 
          Diff (i, v, _) -> 
            a' := Diff(i, arr.(i), preva');
            arr.(i) <- v;
          | _ -> failwith "error")

      | Diff (_, _, a''), Some preva'  -> 
        explore_and_inverse a'' (Some a');
        (match !ret_node, !preva' with 
          Arr arr, Diff(i, v, _) ->
            a' := Diff(i, arr.(i), preva');
            arr.(i) <- v;
          | _ -> failwith "error")
      
    in
    explore_and_inverse a None;
    ret_node

  let get a i = 
    let rec loop_through = function 
      Arr a -> a.(i) (*Index out of bounds error are handled automatically*)
    | Diff (idx, burriedV, _) when idx = i -> burriedV 
    | Diff (_, _, next) -> loop_through !next
    in
    a := !(reroot a);
    loop_through !a

  let set a i v = 
    a := !(reroot a);
    match !a with 
    Arr arr  -> 
      let ret = ref !a in
      a := Diff (i, arr.(i), ret);
      arr.(i) <- v;
      ret
    | _ -> failwith "error";
end

(* ==================== *)
(* ===== Semi persistants ===== *)
(* ==================== *)

module FuncArray3 = struct
  type 'a t = 'a data ref
  and 'a data = Arr of 'a array | Diff of int * 'a * 'a t

  let make n v = ref (Arr (Array.make n v))

  let reroot a = 
    let rec explore_and_inverse a' =
      match !a' with
      | Arr arr -> arr 
      | Diff(i, v, a') -> 
        let arr = explore_and_inverse a' in
        arr.(i) <- v; 
        arr
    in
    a := Arr (explore_and_inverse a); (*En réalité, on peut faire mieux, car ici, on a recrée le block Arr, mais cela simplie vachement le code*)
    a

  let get a i = 
    (*requires{a n'est pas une version future d'une version déja utilisée}*)
    let rec loop_through = function 
      Arr a -> a.(i) (*Index out of bounds error are handled automatically*)
    | Diff (idx, burriedV, _) when idx = i -> burriedV 
    | Diff (_, _, next) -> loop_through !next
    in
    a := !(reroot a);
    loop_through !a

  let set a i v = 
    a := !(reroot a);
    match !a with 
    Arr arr  -> 
      let ret = ref !a in
      a := Diff (i, arr.(i), ret);
      arr.(i) <- v;
      ret
    | _ -> failwith "error";
end

(* ==================== *)
(* ===== n-reines ===== *)
(* ==================== *)


module SimpleGraphics = struct
  type board = bool FuncArray2.t 

  let print_board board n pos = 
    let emptyBlack = [| "█████";
                        "█████";
                        "█████"|] in
    let fullWhite = [|  "     ";
                        "  Q  ";
                        "     "|] in
    let fullBlack = [|  "█████";
                        "█ Q █";
                        "█████"|] in
    let emptyWhite = [| "     ";
                        "     ";
                        "     "|] in
    let s = ref "" in 
    for i = 0 to n - 1 do 
      for k = 0 to 2 do
        for j = 0 to n - 1 do 
          if (i + j) mod 2 = 0 then 
            if FuncArray2.get board (pos n i j) then s := !s ^ fullBlack.(k)
            else s := !s ^ emptyBlack.(k)
          else 
            if FuncArray2.get board (pos n i j) then s := !s ^ fullWhite.(k)
            else s := !s ^ emptyWhite.(k);
        done;
        s := !s ^ "\n";
      done;
    done;
    Printf.printf "%s" !s;
end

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
    for i = 1 to n - 1 do
      (* upper left diag *)
      if r - i >= 0 && c - i >= 0 && A.get board (pos n (r - i) (c - i)) then
        raise Inconsistent;
      (* upper right diag *)
      if r - i >= 0 && c + i < n && A.get board (pos n (r - i) (c + i)) then
        raise Inconsistent;
      (* lower left diag *)
      if r + i < n && c - i >= 0 && A.get board (pos n (r + i) (c - i)) then
        raise Inconsistent;
      (* lower right diag *)
      if r + i < n && c + i < n && A.get board (pos n (r + i) (c + i)) then
        raise Inconsistent
    done;
    true
  with Inconsistent -> false

exception Success of board

let rec nqueens_inner board n col = 
  if col >= n then raise (Success board)

  else
    for row = 0 to n - 1 do
      let board = A.set board (pos n row col) true in
      if is_consistent board n (row, col) then 
        nqueens_inner board n (col+1)

    done

let nqueens n =
  try
    nqueens_inner (A.make (n * n) false) n 0;
    false
  with Success board -> SimpleGraphics.print_board board n pos; true

let _ = nqueens  20;
