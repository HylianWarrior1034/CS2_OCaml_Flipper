type source = Mock | Live

(* Mock data is the default. Set CS2_API=live to call steamwebapi.com. *)
let source : source =
  match Sys.getenv_opt "CS2_API" with
  | None | Some "" | Some "mock" -> Mock
  | Some "live" -> Live
  | Some other -> failwith (Printf.sprintf "CS2_API must be \"mock\" or \"live\", not %S" other)

let respond (status : Dream.status) (fields : (string * Yojson.Basic.t) list) : Dream.response Lwt.t =
  Dream.json ~status
    ~headers:[ ("Access-Control-Allow-Origin", "*") ]
    (Yojson.Basic.to_string (`Assoc (fields @ [ ("code", `Int (Dream.status_to_int status)) ])))

let ok (data : Yojson.Basic.t) : Dream.response Lwt.t = respond `OK [ ("data", data) ]

let error (status : Dream.status) (message : string) : Dream.response Lwt.t =
  respond status [ ("message", `String message) ]

let not_found (item_hash : string) : Dream.response Lwt.t =
  error `Not_Found
    (Printf.sprintf "No item called \"%s\". Use the full market name, such as AK-47 | Redline (Field-Tested)." item_hash)

(* Failures of the live API must reach the page as a message, not as a dropped request. *)
let with_api_errors (f : unit -> Dream.response Lwt.t) : Dream.response Lwt.t =
  Lwt.catch f (function
    | Cs2_watch.Api_error message -> error `Bad_Gateway message
    | exn ->
      Dream.error (fun log -> log "%s" (Printexc.to_string exn));
      error `Bad_Gateway "Could not read the response from steamwebapi.com.")

let status () : Dream.response Lwt.t = ok (`Assoc [ ("mock", `Bool (source = Mock)) ])

let item_data (api_key : string) (item_hash : string) : Dream.response Lwt.t =
  with_api_errors (fun () ->
    let%lwt item_json =
      match source with
      | Mock -> Lwt.return (Mock_api.item item_hash)
      | Live -> Lwt.map Option.some (Cs2_watch.request_item api_key item_hash)
    in
    match item_json with
    | None -> not_found item_hash
    | Some item_json ->
      let item = Cs2_watch.yojson_to_steam_item item_json in
      ok
        (`Assoc
          [ ("hash_name", `String item.itemName);
            ("group", `String item.itemGroup);
            ("type", `String item.itemType);
            ("id", `String item.itemId);
            ("price", `Float item.lowestSellPrice) ]))

let max_history = 30

let item_history (api_key : string) (item_hash : string) (interval : string) : Dream.response Lwt.t =
  with_api_errors (fun () ->
    let%lwt history_json =
      match source with
      | Mock -> Lwt.return (Mock_api.history item_hash)
      | Live ->
        Lwt.map Option.some
          (Cs2_watch.request_item_history api_key item_hash "steam" "steam" interval)
    in
    match history_json with
    | None | Some [] -> not_found item_hash
    | Some history_json ->
      let points =
        Core.List.take (Cs2_watch.yojson_to_history history_json) max_history
        |> List.map (fun (point : Cs2_watch.price_point) ->
            `Assoc
              [ ("price", `Float point.price);
                ("date", `String (Printf.sprintf "%04d-%02d-%02d" point.time.year point.time.month point.time.day)) ])
      in
      ok (`List points))

let item_prediction (prices : float list) : Dream.response Lwt.t =
  ok (`Assoc [ ("prediction", `Float (Prediction.predict prices)) ])
