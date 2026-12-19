let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let top3 nums cmp =
  let tbl = Hashtbl.create 1024 in
  List.iter (fun x ->
    let n = Option.value (Hashtbl.find_opt tbl x) ~default:0 in
    Hashtbl.replace tbl x (n + 1)) nums;

  let a = ref None in
  let b = ref None in
  let c = ref None in

  Hashtbl.iter (fun k v ->
    let insert x =
      match x with
      | None -> true
      | Some (_, n) -> cmp v n < 0
    in
    if insert !a then begin
      c := !b;
      b := !a;
      a := Some (k, v)
    end
    else if insert !b then begin
      c := !b;
      b := Some (k, v)
    end
    else if insert !c then
      c := Some (k, v)
  ) tbl;

  match !a, !b, !c with
  | Some (a, _), Some (b, _), Some (c, _) -> a * b * c
  | _ -> failwith "less than 3!?"

let () =
  let nums =
    read_input "input.txt"
    |> List.map (fun s -> int_of_string (String.trim s))
  in
  Printf.printf "Part 1: %d\n" (top3 nums (fun a b -> compare b a));
  Printf.printf "Part 2: %d\n" (top3 nums compare)
