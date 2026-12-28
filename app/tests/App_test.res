open Vitest
open Bindings
open ReactTestingLibrary
open JsDom

let respond = (data): fakeResponse => {
  ok: true,
  json: () => Promise.resolve({"data": data}),
}

let history = Array.fromInitializer(~length=12, i => {"date": `2024-01-${Int.toString(30 - i)}`, "price": 12.5})

let stubServer = (~mock, ~prediction, requested: array<string>) =>
  stubFetch(url => {
    requested->Array.push(url)
    if url->String.includes("/status") {
      Promise.resolve(respond(Obj.magic({"mock": mock})))
    } else if url->String.includes("/item/history") {
      Promise.resolve(respond(Obj.magic(history)))
    } else if url->String.includes("/item/prediction") {
      Promise.resolve(respond(Obj.magic({"prediction": prediction})))
    } else {
      Promise.resolve(respond(Obj.magic({"price": 12.5})))
    }
  })

afterEach(() => {
  cleanup()
  RescriptReactRouter.push("/")
})

testAsync("shows the server's prediction, whichever way it goes", async t => {
  t->assertions(3)
  let requested = []
  stubServer(~mock=true, ~prediction=0.2, requested)
  render(<App />)
  (await screen->findByText("80% CHANCE TO GO DOWN"))->expect->toBeInTheDocument
  requested
  ->Array.some(url => url->String.includes("item_hash=SG%20553%20%7C%20Lush"))
  ->expect
  ->Expect.toBe(true)
  requested->Array.some(url => url->String.includes("data10=12.5"))->expect->Expect.toBe(true)
})

testAsync("asks for an API key when the server uses live data", async t => {
  t->assertions(1)
  stubServer(~mock=false, ~prediction=0.5, [])
  render(<App />)
  (await screen->findByLabelText("Steam Web API key"))->expect->toBeInTheDocument
})

testAsync("says when the server is not running", async t => {
  t->assertions(1)
  stubFetch(_ => Promise.reject(Failure("connection refused")))
  render(<App />)
  (await screen->findByText("Can't reach the server at http://localhost:8080. Is it running?"))
  ->expect
  ->toBeInTheDocument
})

testAsync("alerts when a watched price crosses its threshold", async t => {
  t->assertions(2)
  stubServer(~mock=true, ~prediction=0.5, [])
  RescriptReactRouter.push("/watcher")
  render(<App />)
  (await screen->findByLabelText("Item name"))->change({"target": {"value": "AK-47 | Redline (Field-Tested)"}})
  screen->getByLabelText("Price in USD")->change({"target": {"value": "12"}})
  screen->getByText("Add")->click
  (await screen->findByText("ALERT"))->expect->toBeInTheDocument
  screen->getByText("Now $12.50")->expect->toBeInTheDocument
})

test("new watched items never reuse an id that is still in the list", t => {
  t->assertions(1)
  let item = (id): Watch.t => {id, itemHash: "a", threshold: Below, target: 1.}
  Watch.nextId([item(2)])->expect->Expect.toBe(3)
})
