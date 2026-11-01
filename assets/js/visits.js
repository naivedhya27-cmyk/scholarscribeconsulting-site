/* Scholar Scribe visit count: one message per page view to the site's own counter, with the page path and the host
   name of the referring site. Sets no cookie and stores nothing in the browser. */
(function () {
  try {
    var r = "";
    try { if (document.referrer) r = new URL(document.referrer).host; } catch (e) {}
    var b = JSON.stringify({ p: location.pathname, r: r });
    var u = "https://ssc-visits.vercel.app/api/v";
    if (navigator.sendBeacon) navigator.sendBeacon(u, b);
    else if (window.fetch) fetch(u, { method: "POST", body: b, keepalive: true, mode: "no-cors", credentials: "omit" });
  } catch (e) {}
})();
