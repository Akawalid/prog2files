type 'var expr =
  | Var of 'var
  | Int of int
  | Plus of 'var expr * 'var expr
  | Times of 'var expr * 'var expr

class virtual ['var, 'res] arith_visitor =
  object (self)
    method virtual visit_var : 'var -> 'res
    method virtual visit_int : int -> 'res
    method virtual visit_plus : 'var expr -> 'var expr -> 'res
    method virtual visit_times : 'var expr -> 'var expr -> 'res

    method visit_expr (e : 'var expr) : 'res =
      match e with
      | Var v -> self#visit_var v
      | Int i -> self#visit_int i
      | Plus (a, b) -> self#visit_plus a b
      | Times (a, b) -> self#visit_times a b
  end

(* Exercice 6 *)
class ['var] eval (l : ('var * int) list) =
  object
    inherit ['var, int] arith_visitor as super

    method visit_var x =
      match List.find_opt (fun (x', _) -> x' = x) l with
      | None -> failwith "variable not in namespace"
      | Some (_, v) -> v

    method visit_int i = i
    method visit_plus e1 e2 = super#visit_expr e1 + super#visit_expr e2
    method visit_times e1 e2 = super#visit_expr e1 * super#visit_expr e2
  end

let%test "eval int" =
  let e = Int 4 in
  let visitor = new eval [] in
  let result = visitor#visit_expr e in
  result = 4

let%test "eval var" =
  let e = Var "my_var" in
  let visitor = new eval [ ("x", 1); ("my_var", 2); ("y", 3) ] in
  let result = visitor#visit_expr e in
  result = 2

let%test "eval complex" =
  (* x + 5 * (4 * (y + 1)) *)
  let e = Plus (Var "x", Times (Int 5, Times (Int 4, Plus (Var "y", Int 1)))) in
  let visitor = new eval [ ("x", 3); ("y", -6) ] in
  let result = visitor#visit_expr e in
  result = -97

(* Exercice 7 *)

class ['var] const_eval =
  object (self)
    inherit ['var, 'var expr] arith_visitor
    method visit_var x = Var x
    method visit_int i = Int i

    method visit_plus e1 e2 =
      match (self#visit_expr e1, self#visit_expr e2) with
      | Int v1, Int v2 -> Int (v1 + v2)
      | e1, e2 -> Plus (e1, e2)

    method visit_times e1 e2 =
      match (self#visit_expr e1, self#visit_expr e2) with
      | Int v1, Int v2 -> Int (v1 * v2)
      | e1, e2 -> Times (e1, e2)
  end

let%test "const_eval transforms" =
  (* x + (5 * 4) * (y + (1 + 10)) *)
  let e =
    Plus
      ( Var "x",
        Times (Times (Int 5, Int 4), Plus (Var "y", Plus (Int 1, Int 10))) )
  in
  let visitor = new const_eval in
  let new_e = visitor#visit_expr e in
  new_e = Plus (Var "x", Times (Int 20, Plus (Var "y", Int 11)))

let%test "const_eval correct" =
  (* x + (5 * 4) * (y + (1 + 10)) *)
  let e =
    Plus
      ( Var "x",
        Times (Times (Int 5, Int 4), Plus (Var "y", Plus (Int 1, Int 10))) )
  in
  let visitor = new const_eval in
  let new_e = visitor#visit_expr e in
  let evaluator = new eval [ ("x", 3); ("y", -6) ] in
  let expected = evaluator#visit_expr e in
  let result = evaluator#visit_expr new_e in
  expected = result

(* Exercice 8 *)
class ['var] permutation_of (ex : 'var expr) =
  object
    inherit ['var, bool] arith_visitor
    val e = ex
    method visit_var x = Var x = e
    method visit_int i = Int i = e

    method visit_plus e1 e2 =
      match e with
      | Plus (e1', e2') ->
          let visitor1 = new permutation_of e1' in
          let visitor2 = new permutation_of e2' in
          (visitor1#visit_expr e1 && visitor2#visit_expr e2)
          || (visitor1#visit_expr e2 && visitor2#visit_expr e1)
      | _ -> false

    method visit_times e1 e2 =
      match e with
      | Times (e1', e2') ->
          let visitor1 = new permutation_of e1' in
          let visitor2 = new permutation_of e2' in
          (visitor1#visit_expr e1 && visitor2#visit_expr e2)
          || (visitor1#visit_expr e2 && visitor2#visit_expr e1)
      | _ -> false
  end

let%test "swap args equal" =
  let e1 = Plus (Var "x", Int 3) in
  let e2 = Plus (Int 3, Var "x") in
  let visitor = new permutation_of e1 in
  visitor#visit_expr e2

let%test "complex permutation" =
  (* x + ((5 * 4) * (y + (1 + 10))) *)
  let e1 =
    Plus
      ( Var "x",
        Times (Times (Int 5, Int 4), Plus (Var "y", Plus (Int 1, Int 10))) )
  in
  (* ((y + (10 + 1)) * (5 * 4)) + x *)
  let e2 =
    Plus
      ( Times (Plus (Var "y", Plus (Int 10, Int 1)), Times (Int 5, Int 4)),
        Var "x" )
  in
  let visitor = new permutation_of e1 in
  visitor#visit_expr e2
