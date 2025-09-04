let distinguish1 a = 
  let len = Array.length a in
  if len = 0 then true
  else 
    let ref0 = a.(0) in
    let rec loop i = 
      if i >= len then true
      else if a.(i) = ref0 then loop (i+1)
      else false
    in
    loop 1
;;

type t =
 | Node of t * int * t
 | Leaf
let rec complet42_compact n =
 if n = 0 then Leaf
 else 
  let child_comp = complet42_compact (n-1) in
  Node (child_comp, 42, child_comp)
