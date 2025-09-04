type lit = Lint of int | Lbool of bool | Lstring of string | Lunit
[@@deriving show]

type uop = Not | Neg [@@deriving show]

type bop = Add | Sub | Mult | Div | And | Or | Eq | Le | Ge | Lt | Gt
[@@deriving show]

type ident = string [@@deriving show]
type funid = int [@@deriving show]

type expr =
  | Lit of lit
  | Var of ident
  | App of expr * expr
  (* let x = e1 in e2 *)
  | Let of ident * expr * expr
  (* unary expression, like `-1` *)
  | Uop of uop * expr
  (* binary expression, like `4 + 2` *)
  | Bop of bop * expr * expr
  (* if e1 then e2 else e3 *)
  | Ite of expr * expr * expr
  | Print of expr
  (* === Specific to input language *)
  (* A recursive function: `fix of name -> fun param -> body` *)
  | Fix of
      ident (* Name of function (for recursive calls) *)
      * ident (* Name of parameter *)
      * expr (* Function body *)
  (* === Specific to output language *)
  | Clos of funid * expr array (* A converted function *)
  | Arg (* Parameter of current function. *)
  | Current_closure (* The closure currently being executed. *)
  | EnvVar of int (* Variable to be searched in current environment. *)
[@@deriving show]

type decl =
  | DLet of ident * expr
  (* Specific to output language *)
  | DFun of funid (* Function identifier *) * expr (* Function body *)
[@@deriving show]

type program = decl list
