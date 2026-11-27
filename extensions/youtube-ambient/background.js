let busy = false;
async function sample() {
  if (busy) return;
  busy = true;
  try {
    const [tab] = await browser.tabs.query({active: true, currentWindow: true});
    if (!tab || !tab.url || !/^https?:\/\/(www\.)?youtube\.com\//.test(tab.url)) return;
    const shot = await browser.tabs.captureTab(tab.id, {format: 'jpeg', quality: 35});
    const img = new Image();
    img.src = shot;
    await img.decode();
    const canvas = document.createElement('canvas');
    canvas.width = 24; canvas.height = 14;
    const ctx = canvas.getContext('2d', {willReadFrequently: true});
    ctx.drawImage(img, 0, 0, 24, 14);
    const pixels = ctx.getImageData(0, 0, 24, 14).data;
    // Sample the center video region, avoiding browser chrome and most page UI.
    let r = 0, g = 0, b = 0, n = 0;
    for (let y = 2; y < 12; y++) for (let x = 2; x < 22; x++) {
      const i = (y * 24 + x) * 4;
      const lum = (pixels[i] * .2126 + pixels[i+1] * .7152 + pixels[i+2] * .0722);
      if (lum < 12 || lum > 245) continue;
      r += pixels[i]; g += pixels[i+1]; b += pixels[i+2]; n++;
    }
    if (!n) return;
    const color = '#' + [r/n, g/n, b/n].map(v => Math.round(v).toString(16).padStart(2, '0')).join('');
    await fetch('http://127.0.0.1:8765/color', {method: 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify({color})});
  } catch (_) {
    // Capture may be unavailable on protected or inactive tabs; retry next tick.
  } finally { busy = false; }
}
setInterval(sample, 900);
