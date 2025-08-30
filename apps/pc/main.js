const { app, BrowserWindow } = require('electron')
const path = require('path')
const express = require('express')
const WebSocket = require('ws')

function createWindow() {
  const win = new BrowserWindow({
    width: 900,
    height: 640,
    webPreferences: {
      nodeIntegration: true,
      contextIsolation: false
    }
  })
  win.loadFile(path.join(__dirname, 'public', 'index.html'))
}

app.whenReady().then(() => {
  createWindow()
  app.on('activate', function () {
    if (BrowserWindow.getAllWindows().length === 0) createWindow()
  })
})

// Simple HTTP preview server for OBS Browser Source (optional)
const httpPort = process.env.HTTP_PREVIEW_PORT || 5002
const httpApp = express()
httpApp.use(express.static(path.join(__dirname, 'public')))
httpApp.listen(httpPort, () => console.log('HTTP preview server listening on', httpPort))

// Simple WS signaling server for dev (port configurable)
const signalingPort = process.env.SIGNALING_PORT || 5001
const wss = new WebSocket.Server({ port: signalingPort })
wss.on('connection', ws => {
  console.log('Signaling client connected')
  ws.on('message', msg => {
    // relay messages to all other clients (very simple)
    wss.clients.forEach(client => {
      if (client !== ws && client.readyState === WebSocket.OPEN) {
        client.send(msg)
      }
    })
  })
})
