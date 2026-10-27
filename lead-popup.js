/* Case study / insight pages: borrow the lead form (#lead-form) from index.html so the header
   "Build My Growth Plan" button opens the same popup here. index.html stays the only copy of the form;
   its own script binds .site-header-cta. Until it loads, the button still links to the homepage form. */
(function () {
  var home = new URL("index.html", document.currentScript.src);

  fetch(home)
    .then(function (r) { return r.ok ? r.text() : Promise.reject(r.status); })
    .then(function (html) {
      var section = new DOMParser().parseFromString(html, "text/html").getElementById("lead-form");
      if (!section) return;
      section = document.adoptNode(section);
      section.style.display = "contents";   // no box on this page: only the popup shows
      section.querySelector(".mlc-wrap").style.display = "none";
      document.body.appendChild(section);

      // parsed scripts are inert: swap in live copies so they run
      section.querySelectorAll("script").forEach(function (old) {
        var s = document.createElement("script");
        s.textContent = old.textContent;
        old.replaceWith(s);
      });
    })
    .catch(function (err) { console.error("Lead popup not loaded:", err); });
})();
