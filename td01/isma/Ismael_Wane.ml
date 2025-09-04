(*
EX1
  1.1. 4b
  1.2. 7b
  2.
  let equivalents a = 
  for i=0 to (Array.length a) do 
    if a.(i) != a.(0) then false
  done;
  true
;;
  EXO2:
  1.1. 2b
  1.2. 5b
  2.
  let equivalents a = 
  for i=0 to (Array.length a) do 
    if a.(i) != a.(0) then false
  done;
  true
;;
  EX3:
  1. 7b
  2. 2^k - 1
  3.
  let rec complet42_compact n =
  if n = 0 then Leaf
  else 
    let c = complet42_compact (n-1) in
    Node (c, 42, c)
  EX4
  1. 2^n
  2. 2^n
  EX5:
  1. n
  2.
   t1: 
    42 -> 42 -> 42 | 0 
             -> 42 | 0 
       -> 42 -> 42 | 0 
             -> 42 | 0 
   t2: 
    43 -> 43 -> 43 | 0 
             -> 42 | 0 
       -> 42 -> 42 | 0 
             -> 42 | 0 

*)
