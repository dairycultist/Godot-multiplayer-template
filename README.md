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

The high-level structure is as follows.

### Data syncing

Before connecting to a server, your client creates a **PDO** (Player Data Object)
for yourself. PDOs are a dictionary of properties of a player. It by default only
includes the username (editable via the built-in title scene), but you can put
any information you want in this, like team, character, health, or whatever else.
Upon connecting to a server, your initial PDO is automatically broadcasted to
every peer (client and server). Any changes to the PDO during gameplay are
automatically synced across peers.

Similarly, the server creates a **GDO** (Game Data Object) that it syncs with
all clients automatically, and which serves a similar purpose as PDOs but for
the *gamestate* instead of an individual client's *playerstate*. Think round
number, team score, time of day, or whatever else.

Of course, you also want to take advantage of Godot's built-in `MultiplayerSpawner`
and `MultiplayerSynchronizer`; I just think separating certain variables into
a globally-accessible data structure can help to reduce spaghetti.

### Game logic

When you attempt to connect to a server, an "empty networked scene" is switched
to that implements Godot's multiplayer node stuff. You don't have to know how
it works or what its structure is; all you need to know is that you should not
change the scene yourself after this point. Instead, use `Network.change_map`,
which loads a scene called a **map** within the networked scene (rather than
being set as the scene root, which would require repeatedly reinitializing
Godot's multiplayer node stuff). A map has a special structure that allows you
to put server- and client-specific nodes into one scene.

Maps are able to connect to signals provided by the network that respond to
things like (for a client) successfully connecting to the server (in which case
you may want to switch maps from a loading screen to the game itself), or (for
both the server and clients) a new peer connecting to the server (in which case
you may want to send them some initial information, if not already contained
within the PDOs/GDO, like a MoTD). And because the way signals are handled is
dependent on what map is loaded, you can (for example) have one map act as a
lobby where clients who join have their name put into a UI list, and another map
act as an arena where all players who had already joined get spawned in, and any
clients who join after that are instead put into spectator.

And don't forget about RPCs; you can put those on any node within a map!

### TL;DR

- Every client owns a PDO (Player Data Object) they can update that is synced
across all peers.
- The server owns a GDO (Game Data Object) it can update that is synced across
all peers.
- Maps (scenes with a special structure and way of loading them to facillitate
multiplayer logic) replace scenes.
