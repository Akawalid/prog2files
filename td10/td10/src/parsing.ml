open Monad

(* === Exercice 2 === *)

module Parsing : MONAD = struct
  type 'a t = char list -> (char list * 'a) list

  let return (v : 'a) : 'a t = fun l -> [ (l, v) ]

  let ( >>= ) (m : 'a t) (f : 'a -> 'b t) : 'b t =
   fun l -> List.concat_map (fun (remaining, parse) -> f parse remaining) (m l)
end

(* === Exercice 3 === *)

module type PARSING = sig
  include MONAD

  val choice : 'a t -> 'a t -> 'a t
  (** choix non-déterministe entre deux calculs *)

  val zero : 'a t
  (** l'échec (aucun résultat possible) *)

  val read : char t
  (** lit (et consomme) le premier char du flux d'entrée, échoue si le flux est
      déjà terminé *)

  val eos : bool t
  (** end of stream, indique si le flux est terminé *)

  val run : 'a t -> char list -> (char list * 'a) list
  (** exécute un calcul sur une entrée donnée *)
end

module Parsing2 : PARSING = struct
  type 'a t = char list -> (char list * 'a) list

  let return (v : 'a) : 'a t = fun l -> [ (l, v) ]

  let ( >>= ) (m : 'a t) (f : 'a -> 'b t) : 'b t =
   fun l -> List.concat_map (fun (remaining, parse) -> f parse remaining) (m l)

  let choice (parser1 : 'a t) (parser2 : 'a t) : 'a t =
   fun l -> parser1 l @ parser2 l

  let zero : 'a t = fun _ -> []
  let read : char t = function [] -> [] | c :: tl -> [ (tl, c) ]
  let eos : bool t = fun l -> if l = [] then [ ([], true) ] else []

  let run (parser : 'a t) (input : char list) : (char list * 'a) list =
    List.sort_uniq compare @@ parser input
end

(* === TESTS === *)

let%test_module "Parsing" =
  (module struct
    open Parsing2

    let%test "read empty" = run read [] = []
    let%test "read single char" = run read [ 'a' ] = [ ([], 'a') ]

    let rec read_fixed_string (matches : char list) : bool t =
      match matches with
      | [] -> eos
      | c :: rest ->
          read >>= fun c' -> if c = c' then read_fixed_string rest else zero

    let%test "parse only 'ab'" =
      let parser = read_fixed_string [ 'a'; 'b' ] in
      run parser [ 'a'; 'b' ] = [ ([], true) ]

    let%test "parse aaa|ba" =
      let parser =
        choice
          (read_fixed_string [ 'a'; 'a'; 'a' ])
          (read_fixed_string [ 'b'; 'a' ])
      in
      List.for_all
        (fun (input, ok) ->
          run parser input = if ok then [ ([], true) ] else [])
        [
          ([ 'a'; 'a'; 'a' ], true);
          ([ 'b'; 'a' ], true);
          ([ 'a'; 'b' ], false);
          ([ 'a'; 'a' ], false);
        ]
  end)
