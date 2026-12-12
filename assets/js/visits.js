/* Scholar Scribe visit count: one message per page view to the site's own counter, with the page path and the host
   name of the referring site, and one message when a button is pressed: the WhatsApp chat button (the path "/~wa"
   followed by the page's own path), or a share, copy, calendar or file button ("/~sh", "/~cp", "/~ics", "/~dl" and the
   page's path).
   A page opened from a link someone shared (its address ends in ?from=batch) sends "/~in" and the page's path besides
   its view, and the page's name in the ready chat message gains "sent by a friend", which the reader sees and can
   delete before sending. A page opened from an entry in one of our calendars (?from=cal) sends "/~ca" and the page's
   path besides its view. Sets no cookie and stores nothing in the browser. */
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
  if (/[?&]from=cal(&|$)/.test(location.search)) send("/~ca" + location.pathname, r);
  if (/[?&]from=batch(&|$)/.test(location.search)) {
    send("/~in" + location.pathname, r);
    try {
      [].forEach.call(document.querySelectorAll('a[href^="https://wa.me/917850989290?text="]'), function (a) {
        a.setAttribute("href", a.getAttribute("href").replace(/%5D$/, "%2C%20sent%20by%20a%20friend%5D"));
      });
    } catch (e) {}
  }
  function press(ev) {
    var t = ev.target, a = t && t.closest ? t.closest('a[href^="https://wa.me/"], [data-act]') : null;
    if (!a) return;
    var k = a.getAttribute("data-act") || "wa";
    if (/^(wa|sh|cp|ics|dl)$/.test(k)) send("/~" + k + location.pathname, "");
  }
  try {
    document.addEventListener("click", press, true);
    document.addEventListener("auxclick", press, true);
  } catch (e) {}
})();
