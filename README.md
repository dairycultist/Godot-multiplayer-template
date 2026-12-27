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

Before connecting to a server, you use the UI to create an initial **PDO**
(Player Data Object) for yourself. PDOs are a dictionary of properties of a
player. It by default only includes the username, but you can put any
information you want in this, like team, visual customization, or whatever else.

When you connect to a server, your initial PDO is automatically broadcasted to
every peer (client and server). From then on it is the responsibility of the
programmer to sync it whenever it is changed locally (I'll add a network util...).

Similarly, the server creates a **GDO** (Game Data Object) that it syncs with
all clients automatically when they join, and which serves a similar purpose as
PDOs but for the gamestate instead of an individual client's playerstate.

When you attempt to connect to a server, an "empty networked scene" is switched
to that implements Godot's multiplayer node stuff. You don't have to know how
it works or what its structure is. All you need to know is that you should not
change the scene yourself after this point; instead, you use `Network.change_map`,
which loads a scene called a **map** within the networked scene (rather than
being set as the scene root). A map has a special structure that allows you to
put server- and client-specific nodes into one scene.

Maps are able to connect to signals provided by the network that respond to
things like (for a client) successfully connecting to the server (in which case
you may want to switch maps from a loading screen to the game itself), or (for
both the server and clients) a new peer connecting to the server (in which case
you may want to send them some initial information, if not already contained
within the PDOs/GDO). Maps control game logic like spawning players, sending RPCs
related to gameplay to communicate things like damage across the network, or
acting as a lobby. Anything!

TL;DR, every client owns a PDO (Player Data Object) they can update that other
clients/the server can access, the server owns a GDO (Game Data Object) that it
can update and that clients can access, and maps (scenes with a special structure
and way of loading them to facillitate multiplayer logic) replace scenes.
