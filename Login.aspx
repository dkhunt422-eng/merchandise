<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="merchandise.Login" %>
<!DOCTYPE html>
<%-- 
    ========================================================================
    SILVERCORE PORTAL - STANDALONE ROLE-BASED AUTHENTICATION PAGE
    ========================================================================
    VALIDATION STRATEGY: 100% ASP.NET Server-Side Validation Controls Only.
    No HTML5 'required' attributes. No JavaScript form validation.
    Validators used:
      - asp:RequiredFieldValidator  : Ensures fields are not left blank
      - asp:RegularExpressionValidator : Validates email format pattern
      - asp:ValidationSummary       : Shows all errors in one summary box
    All validators share ValidationGroup="LoginGroup" so they only fire
    when the Sign In button (which also has ValidationGroup="LoginGroup") is clicked.
    ========================================================================
--%>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Sign In &mdash; SilverCore Merchant Platform</title>
    <meta name="description" content="Sign in to SilverCore Merchant Administration and Client Commerce Portal" />

    <%-- Google Inter Typography --%>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet" />

    <%-- Bootstrap 5.3.0 CSS Framework --%>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />

    <%-- SilverCore Design System --%>
    <link href="<%: ResolveUrl("~/Content/site.css") %>" rel="stylesheet" />

    <style>
        /* -------------------------------------------------------
           VALIDATION ERROR STYLES
           ASP.NET validator controls render as <span> tags.
           We style them to appear as small red error messages
           directly below each form field.
           ------------------------------------------------------- */
        .field-validator {
            display: block;
            font-size: 11.5px;
            color: #dc3545;   /* Bootstrap danger red */
            margin-top: 4px;
            font-weight: 500;
        }

        /* ValidationSummary box at the top of the form */
        .validation-summary-errors {
            background: #fff3cd;
            border: 1px solid #ffc107;
            border-radius: 6px;
            padding: 10px 14px;
            margin-bottom: 14px;
            font-size: 12.5px;
            color: #856404;
        }
        .validation-summary-errors ul {
            margin: 0;
            padding-left: 16px;
        }

        /* 
           password-field: visually masks the text like a real password input.
           We use TextMode="SingleLine" (type=text) so JavaScript can autofill it,
           then apply -webkit-text-security:disc so browsers render dots instead of letters.
           Firefox does not support -webkit-text-security, so we use a special
           Unicode "password" font as a cross-browser fallback.
        */
        .password-field {
            -webkit-text-security: disc; /* Chrome, Edge, Safari &mdash; shows dots */
            font-family: "text-security-disc", sans-serif; /* Firefox fallback */
            letter-spacing: 2px;
        }
        /* When the user clicks the eye icon, JS removes this class to reveal text */
        .password-field.revealed {
            -webkit-text-security: none;
            font-family: inherit;
            letter-spacing: normal;
        }
    </style>
</head>
<body>
    <%-- Full-page split-screen layout grid --%>
    <div class="login-layout">

        <%-- ================================================================ --%>
        <%-- SECTION 1: LEFT HERO BRAND PANEL                                 --%>
        <%-- Dark navy panel with brand identity and feature highlights        --%>
        <%-- ================================================================ --%>
        <aside class="login-left">
            <%-- Brand Logo + Name --%>
            <div class="login-brand">
                <div class="login-brand-icon">&#9733;</div>
                <div>
                    <div class="login-brand-name">SilverCore</div>
                    <div class="login-brand-sub">Merchant Administration Platform</div>
                </div>
            </div>

            <%-- Hero Value Proposition --%>
            <div class="login-hero">
                <h1>Manage your silver business with precision.</h1>
                <p>
                    Enterprise resource planning and bullion commerce tailored specifically
                    for silver merchants, refiners, wholesalers, and artisans.
                </p>

                <%-- Feature Highlights --%>
                <ul class="login-features">
                    <li>
                        <span class="feature-check">&#10003;</span>
                        <span>Live MCX bullion spot rate tracking and auto-pricing</span>
                    </li>
                    <li>
                        <span class="feature-check">&#10003;</span>
                        <span>Multi-purity inventory management (999 Fine, 925 Sterling, 800)</span>
                    </li>
                    <li>
                        <span class="feature-check">&#10003;</span>
                        <span>Automated GST-compliant invoicing with line item calculations</span>
                    </li>
                    <li>
                        <span class="feature-check">&#10003;</span>
                        <span>Dedicated client self-service portal for instantaneous order placement</span>
                    </li>
                </ul>
            </div>

            <footer class="login-footer">
                &copy; 2026 SilverCore Technologies Pvt. Ltd. All rights reserved.
            </footer>
        </aside>

        <%-- ================================================================ --%>
        <%-- SECTION 2: RIGHT INTERACTIVE LOGIN FORM PANEL                    --%>
        <%-- All validation is done using ASP.NET server controls ONLY.       --%>
        <%-- No HTML5 required attributes. No JavaScript validation.          --%>
        <%-- ================================================================ --%>
        <main class="login-right">
            <div class="login-form-card">
                <h2 class="login-form-title">Sign in to your account</h2>
                <p class="login-form-sub">Select your portal access level or click a demo profile below.</p>

                <%-- ASP.NET Server Form: All controls inside this form post back to Login.aspx.cs --%>
                <form id="loginForm" runat="server">

                    <%-- ============================================================ --%>
                    <%-- VALIDATION SUMMARY BOX                                       --%>
                    <%-- PURPOSE: asp:ValidationSummary collects all validation error --%>
                    <%--   messages from every validator on this page that belongs to --%>
                    <%--   ValidationGroup="LoginGroup" and displays them in one      --%>
                    <%--   bulleted list at the top of the form.                      --%>
                    <%-- ShowSummary="true" = shows the list box                      --%>
                    <%-- ShowMessageBox="false" = no browser alert() popup            --%>
                    <%-- DisplayMode="BulletList" = renders as <ul> list              --%>
                    <%-- ============================================================ --%>
                    <asp:ValidationSummary
                        ID="vsLogin"
                        runat="server"
                        ValidationGroup="LoginGroup"
                        ShowSummary="true"
                        ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <%-- Server-side error panel (shown when credentials are wrong) --%>
                    <asp:Panel ID="pnlError" runat="server" Visible="false"
                        CssClass="alert alert-danger py-2 mb-3" style="font-size: 13px;">
                        <asp:Literal ID="lblError" runat="server" />
                    </asp:Panel>

                    <%-- ============================================================ --%>
                    <%-- ROLE SELECTION TABS                                          --%>
                    <%-- Toggle between Admin and Customer demo account sets.         --%>
                    <%-- Handled by silvercore.js initLoginPage()                     --%>
                    <%-- ============================================================ --%>
                    <div class="role-tabs">
                        <button type="button" class="role-tab active" id="tab-admin">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align: -2px; margin-right: 6px;"><rect x="4" y="2" width="16" height="20" rx="2" ry="2"/><line x1="9" y1="22" x2="9" y2="22"/><line x1="15" y1="22" x2="15" y2="22"/><line x1="9" y1="6" x2="9" y2="6"/><line x1="15" y1="6" x2="15" y2="6"/><line x1="9" y1="10" x2="9" y2="10"/><line x1="15" y1="10" x2="15" y2="10"/><line x1="9" y1="14" x2="9" y2="14"/><line x1="15" y1="14" x2="15" y2="14"/><line x1="9" y1="18" x2="9" y2="18"/><line x1="15" y1="18" x2="15" y2="18"/></svg>Merchant Admin
                        </button>
                        <button type="button" class="role-tab" id="tab-customer">
                            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align: -2px; margin-right: 6px;"><path d="M6 2L3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z"/><line x1="3" y1="6" x2="21" y2="6"/><path d="M16 10a4 4 0 0 1-8 0"/></svg>Customer Portal
                        </button>
                    </div>

                    <%-- Hidden field: tracks which role tab is active on postback --%>
                    <input type="hidden" id="selected-role" name="selectedRole" value="admin" />

                    <%-- DEMO ACCOUNTS: Click a card to auto-fill credentials --%>
                    <div class="demo-label">DEMO ACCOUNTS (CLICK TO AUTO-FILL)</div>

                    <%-- Admin Demo Cards --%>
                    <div class="demo-accounts" id="admin-demos">
                        <div class="demo-card" data-email="admin@silvercore.in" data-pass="silver@2026"
                             title="Click to auto-fill Rajan Kapoor's credentials">
                            <div class="demo-card-name">Rajan Kapoor</div>
                            <div class="demo-card-role">Merchant Admin</div>
                            <div class="demo-card-creds">admin@silvercore.in<br />silver@2026</div>
                        </div>
                        <div class="demo-card" data-email="vikram@silvercore.in" data-pass="staff@2026"
                             title="Click to auto-fill Vikram Shah's credentials">
                            <div class="demo-card-name">Vikram Shah</div>
                            <div class="demo-card-role">Operations Manager</div>
                            <div class="demo-card-creds">vikram@silvercore.in<br />staff@2026</div>
                        </div>
                    </div>

                    <%-- Customer Demo Cards (hidden by default) --%>
                    <div class="demo-accounts" id="customer-demos" style="display: none;">
                        <div class="demo-card" data-email="priya@silvercore.in" data-pass="client@2026"
                             title="Click to auto-fill Priya Mehta's credentials">
                            <div class="demo-card-name">Priya Mehta</div>
                            <div class="demo-card-role">Verified Client (Retail)</div>
                            <div class="demo-card-creds">priya@silvercore.in<br />client@2026</div>
                        </div>
                        <div class="demo-card" data-email="arjun@silvercore.in" data-pass="client@2026"
                             title="Click to auto-fill Arjun Verma's credentials">
                            <div class="demo-card-name">Arjun Verma</div>
                            <div class="demo-card-role">Wholesale Buyer</div>
                            <div class="demo-card-creds">arjun@silvercore.in<br />client@2026</div>
                        </div>
                    </div>

                    <%-- ============================================================ --%>
                    <%-- FORM FIELD 1: EMAIL ADDRESS                                  --%>
                    <%-- asp:TextBox renders as <input type="email"> in HTML.         --%>
                    <%-- ClientIDMode="Static" keeps the ID exactly "txtEmail"        --%>
                    <%--   so the demo-card autofill in silvercore.js can find it.    --%>
                    <%--                                                               --%>
                    <%-- VALIDATORS ATTACHED:                                          --%>
                    <%-- 1. rfvEmail (RequiredFieldValidator):                         --%>
                    <%--    Fires if the field is empty on submit.                     --%>
                    <%--    ErrorMessage appears in ValidationSummary.                 --%>
                    <%--    Text="*" appears inline next to the field.                 --%>
                    <%-- 2. revEmail (RegularExpressionValidator):                     --%>
                    <%--    Uses a standard email regex to check the format.           --%>
                    <%--    Only fires if the field is non-empty (works with rfv).     --%>
                    <%-- ============================================================ --%>
                    <div class="form-group">
                        <label class="form-label" for="txtEmail">Email Address</label>

                        <asp:TextBox
                            ID="txtEmail"
                            runat="server"
                            TextMode="Email"
                            CssClass="form-control"
                            placeholder="admin@silvercore.in"
                            autocomplete="email"
                            ClientIDMode="Static" />

                        <%-- RequiredFieldValidator: ensures field is not blank --%>
                        <asp:RequiredFieldValidator
                            ID="rfvEmail"
                            runat="server"
                            ControlToValidate="txtEmail"
                            ValidationGroup="LoginGroup"
                            ErrorMessage="Email address is required."
                            Text="&#9888; Email address is required."
                            CssClass="field-validator"
                            Display="Dynamic" />

                        <%-- RegularExpressionValidator: checks valid email format --%>
                        <%-- ValidationExpression: standard RFC-compliant email regex --%>
                        <asp:RegularExpressionValidator
                            ID="revEmail"
                            runat="server"
                            ControlToValidate="txtEmail"
                            ValidationGroup="LoginGroup"
                            ValidationExpression="^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$"
                            ErrorMessage="Please enter a valid email address (e.g. user@domain.com)."
                            Text="&#9888; Please enter a valid email address."
                            CssClass="field-validator"
                            Display="Dynamic" />
                    </div>

                    <%-- ============================================================ --%>
                    <%-- FORM FIELD 2: PASSWORD                                       --%>
                    <%-- asp:TextBox with TextMode="Password" renders as              --%>
                    <%--   <input type="password"> in HTML.                            --%>
                    <%-- ClientIDMode="Static" keeps the ID as "txtPassword"          --%>
                    <%--   so the password toggle in silvercore.js can find it.       --%>
                    <%--                                                               --%>
                    <%-- VALIDATOR ATTACHED:                                           --%>
                    <%-- rfvPassword (RequiredFieldValidator):                         --%>
                    <%--   Fires if the password field is left empty on submit.        --%>
                    <%-- ============================================================ --%>
                    <div class="form-group">
                        <label class="form-label" for="txtPassword">Password</label>
                        <div class="password-wrap">

                            <%-- 
                                WHY TextMode="SingleLine" instead of "Password"?
                                Browser security rules block JavaScript from setting .value
                                on a type="password" input &mdash; so demo-card autofill silently fails.
                                We render a type="text" input and use the CSS property
                                -webkit-text-security:disc (plus font trick for Firefox)
                                to visually mask the characters, giving the same appearance
                                while allowing JS to fill the field normally.
                            --%>
                            <asp:TextBox
                                ID="txtPassword"
                                runat="server"
                                TextMode="SingleLine"
                                CssClass="form-control password-field"
                                placeholder="Enter your password"
                                autocomplete="current-password"
                                ClientIDMode="Static" />

                            <%-- Password show/hide toggle &mdash; handled by silvercore.js --%>
                            <button type="button" id="pwd-toggle" class="password-toggle"
                                    title="Toggle password visibility">
                                <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align: middle;"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                            </button>
                        </div>

                        <%-- RequiredFieldValidator: ensures password is not blank --%>
                        <asp:RequiredFieldValidator
                            ID="rfvPassword"
                            runat="server"
                            ControlToValidate="txtPassword"
                            ValidationGroup="LoginGroup"
                            ErrorMessage="Password is required."
                            Text="&#9888; Password is required."
                            CssClass="field-validator"
                            Display="Dynamic" />

                        <%-- MinimumPasswordLength: Custom validator checks password is at least 6 chars --%>
                        <%-- asp:CustomValidator calls server-side ValidatePasswordLength() in code-behind --%>
                        <asp:CustomValidator
                            ID="cvPasswordLength"
                            runat="server"
                            ControlToValidate="txtPassword"
                            ValidationGroup="LoginGroup"
                            OnServerValidate="ValidatePasswordLength"
                            ErrorMessage="Password must be at least 6 characters."
                            Text="&#9888; Password must be at least 6 characters."
                            CssClass="field-validator"
                            Display="Dynamic" />
                    </div>

                    <%-- ============================================================ --%>
                    <%-- SUBMIT BUTTON                                                 --%>
                    <%-- asp:Button with ValidationGroup="LoginGroup" ensures that     --%>
                    <%--   clicking this button triggers ONLY the validators in        --%>
                    <%--   "LoginGroup", not any validators on other pages/sections.   --%>
                    <%-- CausesValidation="true" is the default, stated explicitly     --%>
                    <%--   here for educational clarity.                               --%>
                    <%-- ============================================================ --%>
                    <asp:Button
                        ID="btnSignIn"
                        runat="server"
                        Text="Sign In to SilverCore"
                        CssClass="btn-signin"
                        OnClick="btnSignIn_Click"
                        ValidationGroup="LoginGroup"
                        CausesValidation="true" />

                    <%-- Role-Based Access Guidance Note --%>
                    <div class="note-box">
                        <strong>Role-Based Access:</strong> SilverCore dynamically routes administrators
                        to the Merchant Admin Hub (<code>~/Admin/Dashboard.aspx</code>) and clients to the
                        Commerce Portal (<code>~/Customer/Dashboard.aspx</code>) based on the account profile.
                    </div>

                </form>
            </div>
        </main>
    </div>

    <%-- ================================================================ --%>
    <%-- SCRIPTS                                                           --%>
    <%-- Bootstrap bundle (needed for JS utilities only, NOT validation)   --%>
    <%-- silvercore.js: demo autofill, tab switch, password toggle only.   --%>
    <%-- IMPORTANT: silvercore.js does NOT do any form validation.         --%>
    <%--   All validation is handled server-side by ASP.NET controls.      --%>
    <%-- ================================================================ --%>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="<%: ResolveUrl("~/Scripts/silvercore.js") %>"></script>
</body>
</html>
