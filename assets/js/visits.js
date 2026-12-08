/* Scholar Scribe visit count: one message per page view to the site's own counter, with the page path and the host
   name of the referring site, and one message when a WhatsApp button is pressed (the path "/~wa" followed by the
   page's own path). Sets no cookie and stores nothing in the browser. */
(function () {
  var u = "https://ssc-visits.vercel.app/api/v";
  function send(p, r) {
    try {
      var b = JSON.stringify({ p: p, r: r || "" });
      if (navigator.sendBeacon) navigator.sendBeacon(u, b);
      else if (window.fetch) fetch(u, { method: "POST", body: b, keepalive: true, mode: "no-cors", credentials: "omit" });
    } catch (e) {}
  }
  var r = "";
  try { if (document.referrer) r = new URL(document.referrer).host; } catch (e) {}
  send(location.pathname, r);
  function wa(ev) {
    var t = ev.target, a = t && t.closest ? t.closest('a[href^="https://wa.me/"]') : null;
    if (a) send("/~wa" + location.pathname, "");
  }
  try {
    document.addEventListener("click", wa, true);
    document.addEventListener("auxclick", wa, true);
  } catch (e) {}
})();
