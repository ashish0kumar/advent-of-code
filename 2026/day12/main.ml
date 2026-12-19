let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let inf = max_int / 4
let step = [| (-1, 0); (1, 0); (0, -1); (0, 1) |]
let sides = [| 0; 1; 2; 3 |]

module S = Set.Make (struct
  type t = int * int

  let compare = compare
end)

let width g = int_of_float (sqrt (float (String.length g)) +. 0.5)

let doors w =
  [| w / 2; ((w - 1) * w) + (w / 2); w / 2 * w; (w / 2 * w) + w - 1 |]

let parse lines =
  let recs = Array.make 256 "" and muns = Array.make 256 "" in
  let close (name, rows) =
    let rows = Array.of_list (List.rev rows) in
    let h = Array.length rows / 2 in
    if h > 0 then begin
      let flat lo = String.concat "" (Array.to_list (Array.sub rows lo h)) in
      recs.(Char.code name) <- flat 0;
      muns.(Char.code name) <- flat h
    end
  in
  let last =
    List.fold_left
      (fun (name, rows) line ->
        match String.trim line with
        | "" -> (name, rows)
        | l when String.starts_with ~prefix:"Room" l ->
            close (name, rows);
            (l.[6], [])
        | l -> (name, l :: rows))
      (' ', []) lines
  in
  close last;
  (recs, muns)

let dijkstra n next src =
  let dist = Array.make n inf in
  let rec go q =
    match S.min_elt_opt q with
    | None -> ()
    | Some ((d, u) as e) ->
        let q = S.remove e q in
        if d > dist.(u) then go q
        else
          go
            (List.fold_left
               (fun q (v, w) ->
                 if d + w < dist.(v) then begin
                   dist.(v) <- d + w;
                   S.add (dist.(v), v) q
                 end
                 else q)
               q (next u))
  in
  dist.(src) <- 0;
  go (S.singleton (0, src));
  dist

let block n next node =
  Array.map
    (fun s ->
      let dist = dijkstra n next (node s) in
      Array.map (fun t -> dist.(node t)) sides)
    sides

let mundane m =
  if m = "" then [||]
  else
    let w = width m in
    let next p =
      Array.to_list step
      |> List.filter_map (fun (dr, dc) ->
          let r = (p / w) + dr and c = (p mod w) + dc in
          if r >= 0 && r < w && c >= 0 && c < w && m.[(r * w) + c] = '.' then
            Some ((r * w) + c, 1)
          else None)
    in
    let d = doors w in
    block (w * w) next (fun s -> d.(s))

let recursive template blocks =
  if template = "" then [||]
  else
    let w = width template in
    let d = doors w in
    let next u =
      let cell = u / 4 and a = u land 3 in
      let b = blocks.(Char.code template.[cell]) in
      let through =
        List.filter_map
          (fun t ->
            if t <> a && b.(a).(t) < inf then Some ((cell * 4) + t, b.(a).(t))
            else None)
          [ 0; 1; 2; 3 ]
      in
      let r = cell / w and c = cell mod w in
      let across =
        match a with
        | 0 when r > 0 -> [ (((cell - w) * 4) + 1, 1) ]
        | 1 when r < w - 1 -> [ (((cell + w) * 4) + 0, 1) ]
        | 2 when c > 0 -> [ (((cell - 1) * 4) + 3, 1) ]
        | 3 when c < w - 1 -> [ (((cell + 1) * 4) + 2, 1) ]
        | _ -> []
      in
      through @ across
    in
    block (w * w * 4) next (fun s -> (d.(s) * 4) + s)

let fewest lines expansions =
  let recs, muns = parse lines in
  let rooms = ref (Array.map mundane muns) in
  for _ = 1 to expansions do
    rooms := Array.map (fun t -> recursive t !rooms) recs
  done;
  (recursive recs.(Char.code 'T') !rooms).(2).(3)

let part1 lines = fewest lines 8

let () =
  let lines = read_input "input.txt" in
  Printf.printf "Part 1: %d\n" (part1 lines)
