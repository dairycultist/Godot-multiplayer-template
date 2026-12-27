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
- PDO is currently only updated across the network on connect; there should be a way to
  change it locally and then broadcast the updated PDO
- there should also be a GDO (game data object), basically just a PDO for the server

## Doc

The high-level structure is as follows:

When you connect to a server, you send a **PDO** (Player Data Object) to every
other connected peer. PDOs are a dictionary of properties of a player.
It by default only includes the username, but you can put any information you
want in this, like team, visual customization, or whatever else. The network
will automatically broadcast a client's initial PDO, but from then on it is
the responsibility of the programmer to update it (I'll add a network util...).

When you attempt to connect to a server, a networked scene is loaded that, once
connected, the server is free to change the **map** of. A map is a scene that is
loaded within the networked scene (rather than being set as the scene root).
Maps are able to connect to signals provided by the network that respond to
things like a new peer joining. Maps control game logic like spawning players,
sending RPCs related to gameplay to communicate things like damage across the
network, or acting as a lobby.

For the most part, you only need to create custom PDOs and maps to make a
multiplayer game.

### Network

`network.gd` provides helpers for hosting, joining, and leaving a server.
DON'T use this to get information about the network; use the local
"multiplayer" property instead (because the host has both the server and
the client, and this property tells you which one a given node is).
DO use this to easily fetch server_node and client_node (the root node of
either environment) and connect to multiplayer API signals.

`network_rpc.gd` provides RPC for fundamental operations on the network
(just sending PDO updates for now).
