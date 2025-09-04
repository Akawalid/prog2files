open Ast
module StringMap = Map.Make (String)

type env = {
  (* In the current context, each variable reference in this map should be
     replaced by the corresponding expression. *)
  vars : expr StringMap.t;
  (* New declarations created by the closure conversion transformation.
     This field is a reference, and is updated on the fly by mutation when
     translating the program. *)
  fun_decls : decl list ref;
}

(* Generates a new fresh function identifier*)
let gen_funid =
  let n = ref (-1) in
  fun () ->
    incr n;
    !n

type var_set = unit StringMap.t

let union (s1 : var_set) (s2 : var_set) : var_set =
  StringMap.union (fun _ _ _ -> Some ()) s1 s2

(* Free variables of an expression. *)
let rec free_vars (e : expr) : var_set =
  match e with
  | Lit _ -> StringMap.empty
  | Var x -> StringMap.singleton x ()
  | App (e1, e2) -> union (free_vars e1) (free_vars e2)
  | Let (x, e1, e2) ->
      let s1 = free_vars e1 in
      let s2 = free_vars e2 in
      StringMap.remove x (union s1 s2)
  | Uop (_, e) -> free_vars e
  | Bop (_, e1, e2) -> union (free_vars e1) (free_vars e2)
  | Ite (e1, e2, e3) ->
      union (union (free_vars e1) (free_vars e2)) (free_vars e3)
  | Print e -> free_vars e
  | Fix (name, x, body) -> 
    let free_in_body = free_vars body in
    let without_param = StringMap.remove x free_in_body in
    StringMap.remove name without_param
  | Clos (_, args) ->  Array.fold_left union StringMap.empty (Array.map free_vars args)
  | Arg -> StringMap.empty
  | Current_closure -> StringMap.empty
  | EnvVar _ -> StringMap.empty

(* Translates an expression. *)
type program_state = {
    last_func: ident option; 
    introduced_by_let: var_set; 
    last_arg: ident;
    env_matching: int StringMap.t
}

let program_state = {
  last_func = None;
  introduced_by_let = StringMap.empty;
  last_arg = "";
  env_matching = StringMap.empty;
  }

let create_closure (env: env) (body: expr) (id: int) = 
  let free_vars = free_vars body in
  let arr = Array.init (StringMap.cardinal free_vars) (fun _ -> Lit(Lunit)) in
  let correspondeces = ref StringMap.empty in
  let _ = StringMap.fold (fun i _ acc -> 
          arr.(acc) <- StringMap.find i env.vars;
          correspondeces := StringMap.add i acc !correspondeces
          ;
          acc + 1
          ) 
          free_vars 0
          in
  
  Clos(id, arr), !correspondeces 
let rec expr (env : env) (e : expr) (program_state: program_state): expr = 
  match e with
  | Lit _ -> e
  | Var x -> 
    if program_state.last_func = None then (*Top level*) e
    else if StringMap.mem x program_state.introduced_by_let then (*x introduced by a let*) e
    else if StringMap.mem x program_state.env_matching then EnvVar (StringMap.find x program_state.env_matching) 
    else if x = program_state.last_arg then Arg
    else if Some x = program_state.last_func then Current_closure
    else e
  | App (e1, e2) -> App(expr env e1 program_state, expr env e2 program_state)
  | Let (x, e1, e2) -> 
    let e1 = expr env e1 program_state in
    let env = {
      vars = StringMap.add x e1 env.vars;
      fun_decls = env.fun_decls
    } in
    let program_state = {
      last_func = program_state.last_func;
      last_arg = program_state.last_arg;
      env_matching = program_state.env_matching;
      introduced_by_let = StringMap.add x () program_state.introduced_by_let
    } in
    let e2 = expr env e2 program_state in
    Let(x, e1, e2)
  | Uop (op, e) -> Uop (op, expr env e program_state)
  | Bop (op, e1, e2) -> Bop (op, expr env e1 program_state, expr env e2 program_state)
  | Ite (e1, e2, e3) ->
      Ite (expr env e1 program_state, expr env e2 program_state, expr env e3 program_state)
  | Print e -> Print (expr env e program_state)
  | Fix (name, arg_name, body) -> 
    let env = {
      vars = StringMap.add arg_name (Var(arg_name)) (StringMap.add name (Var(name)) env.vars);
      fun_decls = env.fun_decls;
    } in
    let id = gen_funid() in
    let closure, cs = create_closure env body id in
    let program_state = {
      introduced_by_let = program_state.introduced_by_let;
      env_matching = cs;
      last_arg = arg_name;
      last_func = Some name
    } in
    let t = DFun(id, expr env body program_state) in
    env.fun_decls := t :: !(env.fun_decls);
    closure
  | Clos (_, _) -> failwith "unexpected symbol"
  | Arg -> failwith "unexpected symbol"
  | Current_closure -> failwith "unexpected symbol"
  | EnvVar _ -> failwith "unexpected symbol"

(* Translates a declaration. *)
let translate_decl fun_decls d =
  match d with
  | DLet (x, e) -> 
    let compiled = expr { fun_decls; vars = StringMap.empty } e program_state in
    (* vars := StringMap.add x compiled !vars; *)
    DLet (x, compiled) 
  | DFun _ -> assert false

(* Translates a full program. *)
let program p =
  let fun_decls = ref [] in
  let p = List.map (translate_decl fun_decls) p in
  !fun_decls @ p
