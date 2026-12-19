let read_input filename =
  In_channel.with_open_text filename In_channel.input_lines

let part1 grid =
  let h = Array.length grid in
  let w = String.length grid.(0) in
  let count = ref 0 in
  for r = 0 to h - 1 do
    for c = 0 to w - 1 do
      if grid.(r).[c] = '#' then
        for d = 1 to min (h - 1 - r) (w - 1 - c) do
          if grid.(r).[c + d] = '#'
             && grid.(r + d).[c] = '#'
             && grid.(r + d).[c + d] = '#'
          then incr count
        done
    done
  done;
  !count

let part2 grid =
  let h = Array.length grid in
  let w = String.length grid.(0) in

  let is_tree r c =
    r >= 0 && r < h && c >= 0 && c < w && grid.(r).[c] = '#'
  in

  let count = ref 0 in
  for r = 0 to h - 1 do
    for c = 0 to w - 1 do
      if is_tree r c then
        for dr = 1 to h - 1 do
          for dc = 0 to w - 1 do
            if is_tree (r + dr) (c + dc)
               && is_tree (r - dc) (c + dr)
               && is_tree (r + dr - dc) (c + dc + dr)
            then incr count
          done
        done
    done
  done;
  !count

let () =
  let grid = read_input "input.txt" |> Array.of_list in
  Printf.printf "Part 1: %d\n" (part1 grid);
  Printf.printf "Part 2: %d\n" (part2 grid)
