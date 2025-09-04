open Closure_conversion

let input_filename =
  match Sys.argv |> Array.to_list |> List.tl with
  | [ file ] -> file
  | _ ->
      Format.eprintf "usage: %s <input-file>\n" Sys.argv.(0);
      exit 1

let report_loc (b, e) =
  let l = b.Lexing.pos_lnum in
  let fc = b.pos_cnum - b.pos_bol + 1 in
  let lc = e.Lexing.pos_cnum - b.pos_bol + 1 in
  Format.eprintf "File \"%s\", line %d, characters %d-%d:\n" input_filename l fc
    lc

let _ =
  let cin = open_in input_filename in
  let lb = Lexing.from_channel cin in
  Printf.eprintf "Parsing input...\n";
  match Parser.file Lexer.token lb with
  | exception Lexer.Lexical_error s ->
      report_loc (Lexing.lexeme_start_p lb, Lexing.lexeme_end_p lb);
      Format.eprintf "lexical error: %s\n@." s;
      exit 1
  | exception Parser.Error ->
      report_loc (Lexing.lexeme_start_p lb, Lexing.lexeme_end_p lb);
      Format.eprintf "syntax error\n@.";
      exit 1
  | ast ->
      close_in cin;
      Printf.eprintf "Running program before closure conversion...\n";
      let str1 = Interp.program false ast in
      Printf.eprintf "Running closure conversion...\n";
      let ast = Closure_conv.program ast in
      Printf.eprintf "Running program after closure conversion...\n";
      let str2 = Interp.program true ast in
      if str1 = str2 then (
        Printf.printf "Outputs match!\n";
        Printf.printf "The common output is:\n=======\n%s\n=======\n" str1)
      else (
        Printf.printf "Outputs DO NOT match!\n";
        Printf.printf "Outputs are:\n-------\n%s\n=======\n%s\n+++++++\n" str1
          str2;
        exit 2)
