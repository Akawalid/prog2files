(* Exercice 1 *)

class counter (initialiser : int) =
  object
    val mutable x = initialiser
    method get () = x
    method incr () = x <- x + 1
  end

let%test_unit "counter" =
  let c = new counter 5 in
  let val1 = c#get () in
  c#incr ();
  let val2 = c#get () in
  c#incr ();
  let val3 = c#get () in
  assert (val1 = 5);
  assert (val2 = 6);
  assert (val3 = 7)

(* Exercice 2 *)
class int_range (lb : int) (ub : int) =
  object
    val curr = new counter lb

    method next () : int option =
      let res = curr#get () in
      if res < ub then (
        curr#incr ();
        Some res)
      else None
  end

let rec foreach r f =
  match r#next () with
  | None -> ()
  | Some n ->
      f n;
      foreach r f

let%test "range" =
  let r = new int_range 2 11 in
  let total = ref 0 in
  foreach r (fun i -> total := !total + i);
  !total = 54

(* Exercice 5 *)
class virtual ['a] iterator =
  object (self)
    method virtual next : unit -> 'a option

    method foreach (f : 'a -> unit) : unit =
      let rec loop () =
        match self#next () with
        | Some x ->
            f x;
            loop ()
        | None -> ()
      in
      loop ()
  end

(* Exercice 3 *)
class iter_int_list (l : int list) =
  object
    inherit [int] iterator
    val mutable curr = l

    method next () : int option =
      match curr with
      (* Check curr, not l *)
      | [] -> None
      | v :: rest ->
          curr <- rest;
          Some v
  end

let%test "iter_int_list" =
  let l = [ 2; 3; 4; 5; 6 ] in
  let total = ref 0 in
  let iter = new iter_int_list l in
  foreach iter (fun (i : int) -> total := !total + i);
  !total = 20

class ['a] iter_list (l : 'a list) =
  object
    inherit ['a] iterator
    val mutable curr = l

    method next () : 'a option =
      match curr with
      | [] -> None
      | v :: rest ->
          curr <- rest;
          Some v
  end

let%test "iter_list" =
  let l = [ "Hello"; " "; "world"; "!" ] in
  let total = ref "" in
  let iter = new iter_list l in
  foreach iter (fun (s : string) -> total := !total ^ s);
  !total = "Hello world!"

(* Exercice 4 *)
type 'a binary_tree = Node of ('a binary_tree * 'a binary_tree) | Leaf of 'a

class ['a] iter_binary_tree (bt : 'a binary_tree) =
  (*Itérator with BFS, becomes very quick after returning the first element*)
  object (self)
    inherit ['a] iterator
    val mutable q = Queue.create ()
    initializer Queue.add bt q

    method next () : 'a option =
      try
        match Queue.take q with
        | Leaf v -> Some v
        | Node (left, right) ->
            Queue.add left q;
            Queue.add right q;
            self#next ()
      with Queue.Empty -> None
  end

let%test "iter_binary_tree" =
  let b =
    Node
      ( Node (Leaf 1, Node (Leaf 2, Leaf 3)),
        Node (Leaf 4, Node (Node (Leaf 5, Leaf 6), Leaf 7)) )
  in
  let total = ref [] in
  let iter = new iter_binary_tree b in
  foreach iter (fun (i : int) -> total := i :: !total);
  let total = List.sort compare !total in
  total = [ 1; 2; 3; 4; 5; 6; 7 ]
