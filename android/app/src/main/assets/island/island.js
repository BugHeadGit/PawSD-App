(function () {
  var bridge = window.PawBridge || {
    ready: function () {},
    resize: function () {},
    open: function () {},
    finished: function () {}
  };

  var island = document.getElementById('island');
  var root = document.documentElement;
  var nodes = {
    icon: document.getElementById('icon'),
    app: document.getElementById('app'),
    title: document.getElementById('title'),
    body: document.getElementById('body')
  };

  var COMPACT_W = 160;
  var COMPACT_H = 36;
  var EXPANDED_W = 340;
  var EDGE = 16;
  var MIN_HOLD = 1500;

  function glyph(inner, fill) {
    var svg =
      "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 48 48'>" +
      "<rect width='48' height='48' rx='11' fill='" + fill + "'/>" + inner + '</svg>';
    return 'data:image/svg+xml;utf8,' + encodeURIComponent(svg);
  }

  var glyphs = {
    charge: glyph("<path d='M27 8 14 27h9l-2 13 13-19h-9z' fill='#000'/>", '#34c759'),
    unplug: glyph(
      "<rect x='11' y='17' width='22' height='14' rx='3' fill='none' stroke='#fff' stroke-width='3'/>" +
        "<rect x='35' y='21' width='3' height='6' rx='1' fill='#fff'/>",
      '#2c2c2e'
    ),
    paw: glyph(
      "<ellipse cx='19' cy='17' rx='3.6' ry='5' fill='#fff1b8'/>" +
        "<ellipse cx='29' cy='17' rx='3.6' ry='5' fill='#fff1b8'/>" +
        "<ellipse cx='12.5' cy='25' rx='3.2' ry='4.7' transform='rotate(-25 12.5 25)' fill='#fff1b8'/>" +
        "<ellipse cx='35.5' cy='25' rx='3.2' ry='4.7' transform='rotate(25 35.5 25)' fill='#fff1b8'/>" +
        "<path d='M24 24c3 0 5 2.5 6.5 5.5 1.5 3 4 3.7 4 6.5 0 2.7-2.2 4-4.6 4-2.3 0-3.7-1-5.9-1s-3.6 1-5.9 1c-2.4 0-4.6-1.3-4.6-4 0-2.8 2.5-3.5 4-6.5C19 26.5 21 24 24 24z' fill='#fff1b8'/>",
      '#ff9d00'
    )
  };

  var queue = [];
  var active = null;
  var busy = false;
  var closing = false;
  var timers = [];
  var dims = null;

  function later(fn, ms) {
    timers.push(setTimeout(fn, ms));
  }

  function cancel() {
    timers.forEach(clearTimeout);
    timers = [];
  }

  function setBox(w, h) {
    island.style.width = w + 'px';
    island.style.height = h + 'px';
  }

  function reflow() {
    void island.offsetWidth;
  }

  function fill(data, cfg) {
    var concealed = cfg.hideBody && data.kind === 'message';
    nodes.app.textContent = concealed ? '' : data.app || '';
    nodes.title.textContent = concealed ? data.app || 'Notification' : data.title || data.app || '';
    nodes.body.textContent = concealed ? 'New notification' : data.body || '';
    nodes.icon.src = data.icon ? 'data:image/png;base64,' + data.icon : glyphs[data.kind] || glyphs.paw;
  }

  function measure(width) {
    var prevW = island.style.width;
    var prevH = island.style.height;
    island.classList.add('measuring', 'open');
    island.style.width = width + 'px';
    island.style.height = 'auto';
    var height = Math.ceil(island.getBoundingClientRect().height);
    island.classList.remove('open');
    island.style.width = prevW;
    island.style.height = prevH;
    reflow();
    island.classList.remove('measuring');
    return height;
  }

  function begin(entry) {
    var cfg = entry.cfg;
    var scale = cfg.scale || 1;
    var cw = COMPACT_W * scale;
    var ch = COMPACT_H * scale;
    var ew = Math.min(EXPANDED_W * scale, Math.max(cw, (cfg.screenW || 360) - EDGE));
    dims = { cw: cw, ch: ch, ew: ew, eh: ch };
    active = entry.data;
    closing = false;

    root.style.setProperty('--u', scale + 'px');
    root.style.setProperty('--ew', ew + 'px');
    fill(entry.data, cfg);

    island.classList.remove('show', 'open');
    island.classList.add('measuring');
    setBox(cw * 0.5, ch);
    reflow();
    island.classList.remove('measuring');

    bridge.resize(cw, ch);

    later(function () {
      island.classList.add('show');
      setBox(cw, ch);
    }, 70);

    later(expand, 560);
    later(close, 1100 + Math.max(MIN_HOLD, cfg.duration || 5000));
  }

  function expand() {
    var eh = measure(dims.ew);
    dims.eh = eh;
    bridge.resize(dims.ew, eh);
    later(function () {
      island.classList.add('open');
      setBox(dims.ew, eh);
    }, 60);
  }

  function close() {
    if (closing) return;
    closing = true;
    cancel();
    island.classList.remove('open');
    setBox(dims.cw, dims.ch);
    later(function () {
      bridge.resize(dims.cw, dims.ch);
      island.classList.remove('show');
    }, 480);
    later(finish, 780);
  }

  function finish() {
    active = null;
    busy = false;
    bridge.finished();
    next();
  }

  function next() {
    if (busy) return;
    var entry = queue.shift();
    if (!entry) return;
    busy = true;
    begin(entry);
  }

  function push(data, cfg) {
    var index = -1;
    for (var i = 0; i < queue.length; i++) {
      if (queue[i].data.key === data.key) {
        index = i;
        break;
      }
    }
    if (index >= 0) {
      queue.splice(index, 1, { data: data, cfg: cfg });
      bridge.finished();
    } else {
      queue.push({ data: data, cfg: cfg });
    }
    while (queue.length > 4) {
      queue.shift();
      bridge.finished();
    }
    next();
  }

  var startX = 0;
  var startY = 0;
  var moved = false;
  var tracking = false;

  island.addEventListener(
    'touchstart',
    function (e) {
      var t = e.touches[0];
      startX = t.clientX;
      startY = t.clientY;
      moved = false;
      tracking = true;
    },
    { passive: true }
  );

  island.addEventListener(
    'touchmove',
    function (e) {
      if (!tracking) return;
      var t = e.touches[0];
      var dx = t.clientX - startX;
      var dy = t.clientY - startY;
      if (Math.abs(dx) > 8 || Math.abs(dy) > 8) moved = true;
      if (dy < -18 && active) {
        tracking = false;
        close();
      }
    },
    { passive: true }
  );

  island.addEventListener('touchend', function () {
    if (tracking && !moved && active) {
      bridge.open(active.key);
      close();
    }
    tracking = false;
  });

  island.addEventListener('touchcancel', function () {
    tracking = false;
  });

  window.PawIsland = { push: push };
  bridge.ready();
})();
