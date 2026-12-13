import assert from 'node:assert/strict'

async function page(path, marker) {
  const res = await fetch(new URL(path, 'https://cheslav.space'), {signal: AbortSignal.timeout(15000)})
  assert.equal(res.status, 200, path)
  const text = await res.text()
  assert(text.length && text.includes(marker), path)
  console.log('OK', path)
  return text
}

await page('/webrtc/speedtest', 'SpeedTest')
const ws = new WebSocket('wss://cheslav.space/webrtc/speedtest/ws')
const timer = setTimeout(() => { throw Error('Room timeout') }, 12000)
ws.onopen = () => ws.send(JSON.stringify({type: 'join', roomId: crypto.randomUUID()}))
ws.onmessage = ({data}) => {
  assert.equal(JSON.parse(data).type, 'joined')
  clearTimeout(timer)
  ws.close()
  console.log('Room joined')
}
