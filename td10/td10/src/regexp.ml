open Parsing.Parsing2

type word = char list

(* === Exercice 4 === *)

let epsilon : word t = return []

(* === Exercice 5 === *)

let char (c : char) : word t =
  read >>= fun c' -> if c = c' then return [ c ] else zero

(* === Exercice 6 === *)

let concat (l1 : word t) (l2 : word t) : word t =
  l1 >>= fun word ->
  l2 >>= fun word' -> return (word @ word')

(* === Exercice 7 === *)

let string (s : string) : word t =
  let rec aux i =
    if i = String.length s then epsilon else concat (char s.[i]) (aux (i + 1))
  in
  aux 0

(* === Exercice 8 === *)
let concat_lazy (l1 : word t) (l2 : unit -> word t) : word t =
  l1 >>= fun word ->
  l2 () >>= fun word' -> return (word @ word')

let rec star (l : word t) : word t =
  choice epsilon @@ concat_lazy l (fun () -> star l)

(* === TESTS === *)
let%test_module "Regexp" =
  (module struct
    let are_in_language (lang : word t) (words : string list) : bool =
      let result = ref true in
      List.iter
        (fun word ->
          let input = List.of_seq (String.to_seq word) in
          let res = run lang input in
          if not (List.exists (fun (remain, _) -> List.length remain = 0) res)
          then (
            Printf.printf "\nword %s is not in the language\n" word;
            result := false))
        words;
      !result

    let are_not_in_language (lang : word t) (words : string list) : bool =
      let result = ref true in
      List.iter
        (fun word ->
          let input = List.of_seq (String.to_seq word) in
          let res = run lang input in
          if List.exists (fun (remain, _) -> List.length remain = 0) res then (
            Printf.printf
              "\nword '%s' is in the language (and it should not be)\n" word;
            result := false))
        words;
      !result

    let%test "ε" =
      are_in_language epsilon [ "" ] && are_not_in_language epsilon [ "a"; "b" ]

    let%test "a" =
      let parser = char 'a' in
      are_in_language parser [ "a" ]
      && are_not_in_language parser [ ""; "aa"; "b" ]

    let%test "aaa|ba" =
      let a = char 'a' in
      let b = char 'b' in
      let parser = choice (concat (concat a a) a) (concat b a) in
      are_in_language parser [ "aaa"; "ba" ]
      && are_not_in_language parser [ ""; "ab"; "aaaa"; "b"; "baa" ]

    let%test "hello world" =
      let parser = string "hello world" in
      are_in_language parser [ "hello world" ]

    let%test "(a|b)*" =
      let parser = star (choice (char 'a') (char 'b')) in
      are_in_language parser [ ""; "a"; "b"; "ab"; "aaaaaaa"; "baab" ]
      && are_not_in_language parser [ "c"; "aabc"; "cbba"; "acb" ]

    let%test "c(a|aa)*" =
      let parser = concat (char 'c') (star (choice (char 'a') (string "aa"))) in
      are_in_language parser [ "ca"; "caaaaaaaa"; "caaa"; "c" ]
      && are_not_in_language parser [ "ab"; "acab"; "ac"; "aaaaa" ]
  end)
