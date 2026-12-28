# CS2 OCaml Flipper

Shows the price history of a CS2 item, estimates whether its price will go up or down tomorrow,
and alerts you when a watched item crosses a price. The server is written in OCaml with
[Dream](https://aantron.github.io/dream/), and the page in [ReScript](https://rescript-lang.org/).

The server uses made-up prices unless you ask for live data, so it needs no API key.

## Start the server

You need OCaml, dune and opam. Run these from the root of the repository:

```
opam install . --deps-only --with-test
dune exec server/src/app.exe
```

It listens on http://localhost:8080.

## Start the page

In a second terminal:

```
cd app
npm install --force
npm start
```

Open http://localhost:5173.

## Use live prices

Start the server with `CS2_API=live`, then enter your [Steam Web API](https://www.steamwebapi.com/)
key on the page:

```
CS2_API=live dune exec server/src/app.exe
```

## Tests

```
dune test
cd app && npm test -- --run
```

## Retrain the price model

This prints the accuracy on held-out rows and replaces the weights built into the server:

```
dune exec server/src/train.exe -- even_dataset.csv server/weights.scm
```

- Rescript-recharts courtesy of https://github.com/cobbweb/rescript-recharts
- Rescript React Vite Template courtesy of https://github.com/jihchi/vitejs-template-react-rescript
