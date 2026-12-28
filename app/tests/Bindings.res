module ReactTestingLibrary = {
  type renderResult

  @module("@testing-library/react")
  external render: React.element => unit = "render"

  @module("@testing-library/react")
  external cleanup: unit => unit = "cleanup"

  @module("@testing-library/react")
  external screen: renderResult = "screen"

  @send external getByText: (renderResult, string) => Webapi.Dom.Element.t = "getByText"
  @send external getByLabelText: (renderResult, string) => Webapi.Dom.Element.t = "getByLabelText"
  @send external findByText: (renderResult, string) => promise<Webapi.Dom.Element.t> = "findByText"
  @send
  external findByLabelText: (renderResult, string) => promise<Webapi.Dom.Element.t> =
    "findByLabelText"

  @module("@testing-library/react") @scope("fireEvent")
  external change: (Webapi.Dom.Element.t, {"target": {"value": string}}) => unit = "change"

  @module("@testing-library/react") @scope("fireEvent")
  external click: Webapi.Dom.Element.t => unit = "click"
}

module JsDom = {
  @send
  external toBeInTheDocument: Vitest.expected<Webapi.Dom.Element.t> => unit = "toBeInTheDocument"
}

type fakeResponse = {ok: bool, json: unit => promise<{"data": Js.Json.t}>}

@val @scope("vi")
external stubGlobal: (string, string => promise<fakeResponse>) => unit = "stubGlobal"

let stubFetch = respond => stubGlobal("fetch", respond)
