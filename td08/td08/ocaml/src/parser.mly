%{
  open Ast
%}

%token AND
%token <bool> CONST_BOOL
%token <int> CONST_INT
%token <string> CONST_STRING
%token ELSE
%token EOF
%token EQUAL
%token FIX
%token FUN
%token GE
%token GT
%token <string> IDENT
%token IF
%token IN
%token LE
%token LET
%token LPAREN
%token LT
%token MINUS
%token MINUS_GT
%token NOT
%token OR
%token PLUS
%token PRINT
%token RPAREN
%token SLASH
%token STAR
%token THEN
%token UNDERSCORE

%nonassoc IN ELSE MINUS_GT
%left OR
%left AND
%left LT LE GT GE EQUAL                       /* < <= > >= <> = */
%left PLUS MINUS                              /* + -  */
%left STAR SLASH                              /* * /  */
%nonassoc uop_prec                            /* - not */

/* Point d'entrée */

%start file
%type <program> file

%%

file: l=decl* EOF { l }

binder:
| UNDERSCORE  { "" }
| id=IDENT    { id }

decl:
| LET id=binder EQUAL e=expr { DLet(id, e) }

%inline uop:
| NOT   { Not }
| MINUS { Neg }

%inline bop:
| PLUS  { Add }
| MINUS { Sub }
| STAR  { Mult }
| SLASH { Div }
| AND   { And }
| OR    { Or }
| EQUAL { Eq }
| LE    { Le }
| GE    { Ge }
| LT    { Lt }
| GT    { Gt }

simple_expr:
| LPAREN e=expr RPAREN { e }
| LPAREN RPAREN
    { Lit Lunit }
| b=CONST_BOOL
    { Lit (Lbool b) }
| i=CONST_INT
    { Lit (Lint i) }
| s=CONST_STRING
    { Lit (Lstring s) }
| id=IDENT
    { Var (id) }

app_expr:
| e1=app_expr e2=simple_expr
    { App (e1, e2) }
| e=simple_expr
    { e }


expr:
| e=app_expr
    { e }
| LET id=binder EQUAL e1=expr IN e2=expr
    { Let (id, e1, e2) }
| FUN id=binder MINUS_GT e=expr
    { Fix ("", id, e) }
| FIX idf=binder id=binder MINUS_GT e=expr
    { Fix (idf, id, e) }
| IF e1=expr THEN e2=expr ELSE e3=expr
    { Ite (e1, e2, e3) }
| e1=expr o=bop e2=expr
    { Bop(o, e1, e2) }
| o=uop e=expr %prec uop_prec
    { Uop(o, e) }
| PRINT e=simple_expr
    { Print e }
