(** AST non typé *)
type expr =
  | Int of int
  | String of string
  | Concat of expr * expr
  | Add of expr * expr
  | Substring of expr * expr * expr
  | Pair of expr * expr
  | Fst of expr
  | Snd of expr

(** Valeurs *)
type value = VInt of int | VString of string | VPair of value * value

(** Évaluateur non typé *)
let rec eval (e : expr) : value =
  match e with
  | Int i -> VInt i
  | String s -> VString s
  | Concat (a, b) -> (
      match (eval a, eval b) with
      | VString sa, VString sb -> VString (sa ^ sb)
      | _ -> failwith "eval error")
  | Add (a, b) -> (
      match (eval a, eval b) with
      | VInt sa, VInt sb -> VInt (sa + sb)
      | _ -> failwith "eval error")
  | Substring (a, b, c) -> (
      match (eval a, eval b, eval c) with
      | VString a, VInt b, VInt c -> VString (String.sub a b c)
      | _ -> failwith "eval error")
  | Pair (a, b) -> VPair (eval a, eval b)
  | Fst e -> (
      match eval e with VPair (a, _) -> a | _ -> failwith "eval error")
  | Snd e -> (
      match eval e with VPair (_, b) -> b | _ -> failwith "eval error")

(* === Exercice 9 === *)
(* Remplacer `|` par la définition de wtexpr *)
type _ wtexpr = |

(* === Exercice 10 === *)
let rec wteval : type t. t wtexpr -> t = fun _ -> failwith "TODO"

(* === Exercice 11 === *)
type _ typ =
  | TInt : int typ
  | TString : string typ
  | TPair : 'a typ * 'b typ -> ('a * 'b) typ

type iswtexpr = IsWT : 't typ * 't wtexpr -> iswtexpr

exception IllTyped

let rec typecheck (_ : expr) : iswtexpr = failwith "TODO"

(* let%test "test_expr" =
  let test_expr (expr : expr) : string =
    let (IsWT (t, e)) = typecheck expr in
    let v = wteval e in
    match t with
    | TInt -> string_of_int v
    | TString -> v
    | TPair (_, _) -> "(_, _)"
  in
  test_expr (Add (Int 3, Fst (Snd (Pair (String "", Pair (Int 12, Int 0))))))
  = "15"

let%test "ill typed add" =
  let e : expr = Add (Int 5, String "") in
  match typecheck e with exception IllTyped -> true | _ -> false

let%test "ill typed concat" =
  let e : expr = Concat (Int 5, String "") in
  match typecheck e with exception IllTyped -> true | _ -> false

let%test "ill typed pair" =
  let e : expr = Fst (Int 1) in
  match typecheck e with exception IllTyped -> true | _ -> false *)
