// Calls to the OCaml server.
let baseUrl = "http://localhost:8080"

type response = {ok: bool}
type body<'data> = {data: 'data, message?: string}
type status = {mock: bool}
type item = {price: float}
type pricePoint = {date: string, price: float}
type prediction = {prediction: float}

@val external fetch: string => promise<response> = "fetch"
@send external json: response => promise<body<'data>> = "json"

let get = async (path: string, params: array<(string, string)>): result<'data, string> => {
  let query =
    params->Array.map(((key, value)) => key ++ "=" ++ encodeURIComponent(value))->Array.joinWith("&")
  switch await fetch(`${baseUrl}${path}?${query}`) {
  | exception _ => Error(`Can't reach the server at ${baseUrl}. Is it running?`)
  | response =>
    switch await json(response) {
    | exception _ => Error("The server sent a response that could not be read.")
    | body if response.ok => Ok(body.data)
    | body => Error(body.message->Option.getOr("The server could not handle the request."))
    }
  }
}

let getStatus = (): promise<result<status, string>> => get("/status", [])

let getItem = (~apiKey, ~itemHash): promise<result<item, string>> =>
  get("/item/data", [("api_key", apiKey), ("item_hash", itemHash)])

// Newest first.
let getHistory = (~apiKey, ~itemHash): promise<result<array<pricePoint>, string>> =>
  get("/item/history", [("api_key", apiKey), ("item_hash", itemHash), ("interval", "1")])

let daysForPrediction = 10

// Takes at least ten prices, newest first.
let getPrediction = (prices: array<float>): promise<result<prediction, string>> =>
  get(
    "/item/prediction",
    prices
    ->Array.slice(~start=0, ~end=daysForPrediction)
    ->Array.mapWithIndex((price, i) => (`data${Int.toString(i + 1)}`, Float.toString(price))),
  )
