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

## Doc

`network.gd` provides helpers for hosting, joining, and leaving a server.
DON'T use this to get information about the network; use the local
"multiplayer" property instead (because the host has both the server and
the client, and this property tells you which one a given node is).
DO use this to easily fetch server_node and client_node (the root node of
either environment).

`client.gd` and `server.gd` script handle multiplayer API signals.

`rpc.gd` provides shared RPCs to client.gd and server.gd for fundamental
multiplayer logic like registering PDOs and changing maps.

Variables named `pdo` represent a Player Data Object, it's a dictionary of
properties of a player. It by default only includes the username, but you
can put any information you want in this, like team, visual customization,
or whatever else.
