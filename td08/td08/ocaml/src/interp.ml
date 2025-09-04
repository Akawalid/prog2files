open Ast
module SMap = Map.Make (String)
module IMap = Map.Make (Int)

type value =
  | Int of int
  | Bool of bool
  | String of string
  | Unit
  | Lam of (value -> value)

type env = {
  after_cc : bool;
  funs : expr IMap.t;
  buffer : Buffer.t;
  globals : value SMap.t;
  vars : value SMap.t;
  arg : value option;
  current_closure : value option;
  env_vars : value array;
}

exception Error of string

let lit = function
  | Lint i -> Int i
  | Lbool b -> Bool b
  | Lstring s -> String s
  | Lunit -> Unit

let uop o v =
  match (o, v) with
  | Not, Bool b -> Bool (not b)
  | Neg, Int i -> Int (-i)
  | _ -> raise (Error "uop")

let bop o v1 v2 =
  match (o, v1, v2) with
  | Add, Int i1, Int i2 -> Int (i1 + i2)
  | Sub, Int i1, Int i2 -> Int (i1 - i2)
  | Mult, Int i1, Int i2 -> Int (i1 * i2)
  | Div, Int i1, Int i2 ->
      if i2 = 0 then raise (Error "Div");
      Int (i1 / i2)
  | And, Bool b1, Bool b2 -> Bool (b1 && b2)
  | Or, Bool b1, Bool b2 -> Bool (b1 || b2)
  | Eq, Int i1, Int i2 -> Bool (i1 = i2)
  | Eq, Bool b1, Bool b2 -> Bool (b1 = b2)
  | Eq, Unit, Unit -> Bool true
  | Le, Int i1, Int i2 -> Bool (i1 <= i2)
  | Ge, Int i1, Int i2 -> Bool (i1 >= i2)
  | Lt, Int i1, Int i2 -> Bool (i1 < i2)
  | Gt, Int i1, Int i2 -> Bool (i1 > i2)
  | _ -> raise (Error "bop")

let rec expr env = function
  | Lit l -> lit l
  | Var x -> ( try SMap.find x env.vars with Not_found -> Printf.printf "aaaa %s" x;
  List.iter (fun (a, _) -> Printf.printf "zzzzzzzzzzz %s" a) (SMap.bindings env.vars);
  raise (Error "Var"))
  | Current_closure -> (
      if not env.after_cc then raise (Error "Current_closure");
      match env.current_closure with Some v -> v | None -> raise (Error "Arg"))
  | EnvVar i -> (
      if not env.after_cc then raise (Error "EnvVar");
      try env.env_vars.(i) with Invalid_argument _ -> raise (Error "EnvVar"))
  | Arg -> (
      if not env.after_cc then raise (Error "Arg");
      match env.arg with Some v -> v | None -> raise (Error "Arg"))
  | App (e1, e2) -> (
      let v1 = expr env e1 in
      match v1 with
      | Lam f ->
          let v2 = expr env e2 in
          f v2
      | _ -> raise (Error "App"))
  | Let (x, e1, e2) ->
      let v1 = expr env e1 in
      let env = { env with vars = SMap.add x v1 env.vars } in
      expr env e2
  | Uop (o, e) ->
      let v = expr env e in
      uop o v
  | Bop (And, e1, e2) -> (
      match expr env e1 with
      | Bool true -> (
          match expr env e2 with Bool _ as v -> v | _ -> raise (Error "&&"))
      | Bool false as v -> v
      | _ -> raise (Error "&&"))
  | Bop (Or, e1, e2) -> (
      match expr env e1 with
      | Bool false -> (
          match expr env e2 with Bool _ as v -> v | _ -> raise (Error "&&"))
      | Bool true as v -> v
      | _ -> raise (Error "&&"))
  | Bop (o, e1, e2) ->
      let v1 = expr env e1 in
      let v2 = expr env e2 in
      bop o v1 v2
  | Ite (e1, e2, e3) -> (
      let v1 = expr env e1 in
      match v1 with
      | Bool true -> expr env e2
      | Bool false -> expr env e3
      | _ -> raise (Error "Ite"))
  | Print e ->
      let v = expr env e in
      (match v with
      | Int i -> Printf.bprintf env.buffer "%d" i
      | Bool b -> Printf.bprintf env.buffer "%B" b
      | String s -> Printf.bprintf env.buffer "%s" s
      | Unit -> Printf.bprintf env.buffer "()"
      | Lam _ -> raise (Error "Print"));
      Unit
  | Fix (f, x, e) ->
      if env.after_cc then raise (Error "Fix");
      let rec res =
        Lam
          (fun v ->
            let env =
              { env with vars = SMap.add x v (SMap.add f res env.vars) }
            in
            expr env e)
      in
      res
  | Clos (fid, es) ->
      if not env.after_cc then raise (Error "Clos");
      let e =
        try IMap.find fid env.funs with Not_found -> raise (Error "Clos")
      in
      let env_vars = Array.map (expr env) es in
      let env =
        {
          env with
          vars = env.globals;
          env_vars;
          arg = None;
          current_closure = None;
        }
      in
      let rec current_closure =
        Lam
          (fun arg ->
            let env =
              {
                env with
                arg = Some arg;
                current_closure = Some current_closure;
              }
            in
            expr env e)
      in
      current_closure

let decl env = function
  | DLet (x, e) ->
      let enve = { env with vars = env.globals } in
      { env with globals = SMap.add x (expr enve e) env.globals }
  | DFun (fid, e) ->
      if not env.after_cc then raise (Error "DFun");
      { env with funs = IMap.add fid e env.funs }

let program after_cc p =
  let env =
    {
      after_cc;
      funs = IMap.empty;
      buffer = Buffer.create 42;
      globals = SMap.empty;
      vars = SMap.empty;
      arg = None;
      current_closure = None;
      env_vars = [||];
    }
  in
  ignore (List.fold_left decl env p);
  Buffer.contents env.buffer
