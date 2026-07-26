extends Node
## Core network architecture foundation managing multiplayer peer states and connectivity.
##
## Architectural role: Network abstraction layer for client/server connection workflows.

## Signals
signal connection_established()
signal connection_failed()
signal server_disconnected()
signal peer_connected_id(peer_id: int)
signal peer_disconnected_id(peer_id: int)

## Constants
const DEFAULT_PORT: int = 7777
const MAX_PLAYERS: int = 8
const DEFAULT_HOST_IP: String = "127.0.0.1"

## Network Status Enum
enum NetworkState {
	OFFLINE,
	CONNECTING,
	HOSTING,
	CONNECTED
}

## Public Properties
var network_state: NetworkState = NetworkState.OFFLINE:
	get = get_network_state

## Private Storage
var _peer: ENetMultiplayerPeer


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


## Initializes the NetworkManager foundation.
func initialize() -> void:
	disconnect_network()
	print("[NetworkManager] Initialized successfully.")


## Prepares server hosting.
func host_game(port: int = DEFAULT_PORT, max_clients: int = MAX_PLAYERS) -> Error:
	disconnect_network()
	_peer = ENetMultiplayerPeer.new()
	var error: Error = _peer.create_server(port, max_clients)
	if error == OK:
		multiplayer.multiplayer_peer = _peer
		network_state = NetworkState.HOSTING
		print("[NetworkManager] Server hosted on port: %d" % port)
	else:
		push_error("[NetworkManager] Failed to host server. Error code: %d" % error)
	return error


## Prepares client connection to host.
func join_game(address: String = DEFAULT_HOST_IP, port: int = DEFAULT_PORT) -> Error:
	disconnect_network()
	_peer = ENetMultiplayerPeer.new()
	var error: Error = _peer.create_client(address, port)
	if error == OK:
		multiplayer.multiplayer_peer = _peer
		network_state = NetworkState.CONNECTING
		print("[NetworkManager] Connecting to server at %s:%d" % [address, port])
	else:
		push_error("[NetworkManager] Failed to create client. Error code: %d" % error)
	return error


## Disconnects active network session cleanly.
func disconnect_network() -> void:
	if _peer:
		_peer.close()
		_peer = null
	multiplayer.multiplayer_peer = null
	network_state = NetworkState.OFFLINE
	print("[NetworkManager] Network disconnected.")


func get_network_state() -> NetworkState:
	return network_state


func is_network_host() -> bool:
	return multiplayer.is_server() and network_state == NetworkState.HOSTING


func _on_peer_connected(id: int) -> void:
	print("[NetworkManager] Peer connected with ID: %d" % id)
	peer_connected_id.emit(id)


func _on_peer_disconnected(id: int) -> void:
	print("[NetworkManager] Peer disconnected with ID: %d" % id)
	peer_disconnected_id.emit(id)


func _on_connected_to_server() -> void:
	network_state = NetworkState.CONNECTED
	print("[NetworkManager] Connected to server successfully.")
	connection_established.emit()


func _on_connection_failed() -> void:
	network_state = NetworkState.OFFLINE
	push_error("[NetworkManager] Connection to server failed.")
	connection_failed.emit()


func _on_server_disconnected() -> void:
	network_state = NetworkState.OFFLINE
	print("[NetworkManager] Server disconnected.")
	server_disconnected.emit()
