open Persistance

(* petit test de performance *)
(* On crée 100_000 versions successives en partant d'un tableau
   de taille 1000, en écrivant différentes valeurs à la case d'indice 0.
   Puis, on calcule la somme de toutes les valeurs à l'indice 0 en
   relisant les versions du tableau.
*)

let bench (module M : PARRAY) : float =
  let rec arrays a n acc =
    if n > 0 then
      let a' = M.set a 0 n in
      arrays a' (n - 1) (a :: acc)
    else acc
  in
  let t0 = Sys.time () in
  let arrs = arrays (M.make 1000 0) 100_000 [] in
  let res = List.fold_left (fun sum a -> sum + M.get a 0) 0 arrs in
  let t1 = Sys.time () in
  assert (res = 5000049999);
  t1 -. t0

let () =
  let res = bench (module NaiveArray) in
  Printf.printf "temps pour NaiveArray: %f\n" res;
  let res = bench (module FuncArray1) in
  Printf.printf "temps pour FuncArray1: %f\n" res;
  let res = bench (module FuncArray2) in
  Printf.printf "temps pour FuncArray2: %f\n" res;
  let res = bench (module FuncArray3) in
  Printf.printf "temps pour FuncArray3: %f\n" res
