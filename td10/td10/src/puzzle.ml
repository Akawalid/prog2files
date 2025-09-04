open Td10.Nondet.Nondet

let ( let* ) = ( >>= )

type aventurier = Alice | Bob | Carla | Dom

let temps_de_marche = function Alice -> 1 | Bob -> 2 | Carla -> 5 | Dom -> 10

let nom = function
  | Alice -> "Alice"
  | Bob -> "Bob"
  | Carla -> "Carla"
  | Dom -> "Dom"

type action =
  | Traverser of aventurier * aventurier
      (** deux aventuriers traversent le pont *)
  | Revenir of aventurier
      (** un aventurier revient en traversant le pont dans l'autre sens *)

let print_action = function
  | Traverser (x, y) -> Printf.printf "%s et %s traversent" (nom x) (nom y)
  | Revenir x -> Printf.printf "%s revient" (nom x)

type trace = action list

let solution : trace t =
  let rec traverse left right time trace =
    if left = [] then if time <= 17 then return (List.rev trace) else fail
    else
      let* a1, a2 =
        choice
          (List.concat_map
             (fun x ->
               List.filter_map
                 (fun y -> if x < y then Some (return (x, y)) else None)
                 left)
             left)
      in
      let left_after = List.filter (fun a -> a <> a1 && a <> a2) left in
      let right_after = a1 :: a2 :: right in
      let time_after = time + max (temps_de_marche a1) (temps_de_marche a2) in
      let trace_after = Traverser (a1, a2) :: trace in
      if left_after = [] then
        if time_after <= 17 then return (List.rev trace_after) else fail
      else
        let* a_back =
          choice
            (List.filter (fun a -> a = Alice || a = Bob) right_after
            |> List.map return)
        in
        let left_final = a_back :: left_after in
        let right_final = List.filter (fun a -> a <> a_back) right_after in
        let time_final = time_after + temps_de_marche a_back in
        let trace_final = Revenir a_back :: trace_after in
        traverse left_final right_final time_final trace_final
  in
  traverse [ Alice; Bob; Carla; Dom ] [] 0 []

let print_trace t =
  List.iter
    (fun a ->
      print_string "\n  ";
      print_action a;
      Printf.printf ";")
    t

let print_run_aux (traces : action list list) =
  let open Printf in
  List.iteri
    (fun i trace ->
      printf "Solution #%d: " (i + 1);
      print_trace trace;
      printf "\n")
    traces

let () = print_run_aux (run solution)
