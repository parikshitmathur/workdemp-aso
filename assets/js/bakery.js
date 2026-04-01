//--seller page ka toggel button--
$(document).ready(function () {
    $('#sidebarCollapse').on('click', function () {
        $('#sidebar').toggleClass('active');
        // Isse content area ko bhi pata chalega ki sidebar move hua hai
    });
});

// login-register-seller-page//
function sxaShowTab(tab) {
    var reg = document.getElementById("tabRegister");
    var login = document.getElementById("tabLogin");
    var forgot = document.getElementById("tabForgot");
    var btns = document.getElementsByClassName("sxa-tab-btn");

    // Save current tab state in Hidden Field
    var hf = document.getElementById("hfActiveTab");
    if (hf) hf.value = tab;

    if (!reg || !login || !forgot) return;

    // Remove active classes
    reg.classList.remove("active");
    login.classList.remove("active");
    forgot.classList.remove("active");

    for (var i = 0; i < btns.length; i++) {
        btns[i].classList.remove("active");
    }

    // Add active class based on selected tab
    if (tab === "register") {
        reg.classList.add("active");
        if (btns.length > 0) btns[0].classList.add("active");
    } else if (tab === "login") {
        login.classList.add("active");
        if (btns.length > 1) btns[1].classList.add("active");
    } else if (tab === "forgot") {
        forgot.classList.add("active");
        // Forgot password doesn't have a top tab button usually, but we keep the logic clean.
    }
}

// UpdatePanel friendly init
function sxaInit() {
    var hf = document.getElementById("hfActiveTab");
    var currentTab = hf ? hf.value : "register";
    sxaShowTab(currentTab);
}

document.addEventListener("DOMContentLoaded", sxaInit);

// Re-bind JavaScript logic after ASP.NET UpdatePanel PostBack
if (typeof (Sys) !== "undefined") {
    Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
        sxaInit();
    });
}





/* ===========================================
  ADMIN PAGE WORK
   =========================================== */


/* ===========================================
  ADMIN TOGGEL BUTTON
   =========================================== */

   
