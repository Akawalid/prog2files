(* Ce fichier sert à tester votre implémentation, pas besoin de le modifier *)
open Persistance

let test (module M : PARRAY) =
  let assert_index_eq arr index res =
    let r = M.get arr index in
    if not (r = res) then
      failwith
        (Format.sprintf
           "Error: expected %i, but the array contains %i at index %i" res r
           index)
  in
  let arr = M.make 5 0 in
  let arr2 = M.set arr 0 5 in
  let arr3 = M.set arr 1 42 in
  assert_index_eq arr 0 0;
  assert_index_eq arr 1 0;
  assert_index_eq arr2 0 5;
  assert_index_eq arr2 1 0;
  assert_index_eq arr3 0 0;
  assert_index_eq arr3 1 42

let () =
  print_endline "Test de NaiveArray...";
  test (module NaiveArray);
  print_endline "Test de FuncArray1...";
  test (module FuncArray1);
  print_endline "Test de FuncArray2...";
  test (module FuncArray2);