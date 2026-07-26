// PRISM — Optional Remote Relay Server (Node.js WebSocket Proxy)
// Allows players to join sessions over remote networks without port forwarding.

const WebSocket = require('ws');
const PORT = process.env.PORT || 7070;

const server = new WebSocket.Server({ port: PORT });
console.log(`[PRISM Relay] Listening on port ${PORT}`);

let rooms = {};

server.on('connection', (ws) => {
    let currentRoom = null;

    ws.on('message', (message) => {
        try {
            const data = JSON.parse(message);
            
            if (data.type === 'create_room') {
                const roomId = data.roomId || Math.random().toString(36).substring(2, 7).toUpperCase();
                rooms[roomId] = { host: ws, clients: [] };
                currentRoom = roomId;
                ws.send(JSON.stringify({ type: 'room_created', roomId }));
                console.log(`[PRISM Relay] Room created: ${roomId}`);
            } else if (data.type === 'join_room') {
                const roomId = data.roomId;
                if (rooms[roomId]) {
                    rooms[roomId].clients.push(ws);
                    currentRoom = roomId;
                    ws.send(JSON.stringify({ type: 'room_joined', roomId }));
                    console.log(`[PRISM Relay] Client joined room: ${roomId}`);
                } else {
                    ws.send(JSON.stringify({ type: 'error', message: 'Room not found' }));
                }
            } else if (data.type === 'relay') {
                if (currentRoom && rooms[currentRoom]) {
                    const room = rooms[currentRoom];
                    if (ws === room.host) {
                        // Forward from host to all clients
                        room.clients.forEach(client => {
                            if (client.readyState === WebSocket.OPEN) {
                                client.send(message);
                            }
                        });
                    } else {
                        // Forward from client to host
                        if (room.host && room.host.readyState === WebSocket.OPEN) {
                            room.host.send(message);
                        }
                    }
                }
            }
        } catch (e) {
            console.error('[PRISM Relay] Error processing message:', e);
        }
    });

    ws.on('close', () => {
        if (currentRoom && rooms[currentRoom]) {
            if (rooms[currentRoom].host === ws) {
                console.log(`[PRISM Relay] Host left room: ${currentRoom}`);
                delete rooms[currentRoom];
            } else {
                rooms[currentRoom].clients = rooms[currentRoom].clients.filter(c => c !== ws);
                console.log(`[PRISM Relay] Client left room: ${currentRoom}`);
            }
        }
    });
});
