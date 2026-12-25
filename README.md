# Godot multiplayer template

## Setting up a server

If you don't want to configure your router to port forward, you can use playit.gg.
You should set up your playit.gg tunnel to forward to the local address/port
`127.0.0.1:19132`. Then, you give other people the address/port of your playit.gg
tunnel to connect to.

## TODO

- Add infrastructure for the server being able to deny a client from initially connecting
  (gives client an error) for a reason decided by the programmer (same username as another
  player, game already started, etc)
- Readd chat
- Lobby
- Readd player spawning (occurs after you start the game from the lobby based on the PDOs we have,
  also locks other players from joining)
