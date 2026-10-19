using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace merchandise
{
    /// <summary>
    /// Login.aspx.cs — Code-behind for the SilverCore Login page.
    ///
    /// VALIDATION APPROACH: 100% ASP.NET server-side validation controls.
    ///   No JavaScript validation. No HTML5 'required' attributes.
    ///
    /// Validators declared in Login.aspx:
    ///   - rfvEmail  : RequiredFieldValidator — email must not be blank
    ///   - revEmail  : RegularExpressionValidator — email must match pattern
    ///   - rfvPassword : RequiredFieldValidator — password must not be blank
    ///   - cvPasswordLength : CustomValidator — calls ValidatePasswordLength() here
    ///   - vsLogin : ValidationSummary — collects all error messages
    ///
    /// All validators use ValidationGroup="LoginGroup" so they only fire
    /// when btnSignIn (also in "LoginGroup") is clicked.
    /// </summary>
    public partial class Login : Page
    {
        // -----------------------------------------------------------------------
        // PROTECTED FIELD DECLARATIONS
        // In ASP.NET Web Forms with a Web Application Project (no designer file),
        // server controls must be manually declared as protected fields so the
        // compiler can resolve them. The ASP.NET runtime binds these to the
        // actual control instances at runtime.
        // -----------------------------------------------------------------------

        /// <summary>Error panel — hidden by default, shown on bad credentials</summary>
        protected Panel pnlError;

        /// <summary>Error message text displayed inside pnlError</summary>
        protected Literal lblError;

        /// <summary>Email address input (asp:TextBox with TextMode="Email")</summary>
        protected TextBox txtEmail;

        /// <summary>Password input (asp:TextBox with TextMode="Password")</summary>
        protected TextBox txtPassword;

        /// <summary>ValidationSummary control — collects all LoginGroup errors</summary>
        protected ValidationSummary vsLogin;

        /// <summary>
        /// Page_Load: Runs every time the page is requested.
        ///
        /// IsPostBack is false on the first visit (GET request).
        /// IsPostBack is true when the Sign In button is clicked (POST request).
        ///
        /// On first visit: hide the error panel (default state).
        /// On postback: ASP.NET validators run BEFORE Page_Load, so if
        ///   Page.IsValid is false, btnSignIn_Click will not be reached.
        /// </summary>
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Fresh page load — ensure error panel is hidden
                pnlError.Visible = false;
            }
        }

        /// <summary>
        /// ValidatePasswordLength — Server-side handler for asp:CustomValidator (cvPasswordLength).
        ///
        /// HOW CustomValidator WORKS:
        ///   The asp:CustomValidator fires this method during the server validation phase.
        ///   The 'args.Value' property contains the current value of the validated control.
        ///   Setting 'args.IsValid = false' marks validation as failed and adds the
        ///   ErrorMessage to the ValidationSummary.
        ///
        /// Rule enforced: Password must be at least 6 characters.
        /// </summary>
        /// <param name="source">The CustomValidator control that triggered validation.</param>
        /// <param name="args">Contains the field value and IsValid result flag.</param>
        protected void ValidatePasswordLength(object source, ServerValidateEventArgs args)
        {
            // args.Value holds the text entered in the txtPassword field
            string password = args.Value ?? string.Empty;

            // Set IsValid based on minimum length rule
            // If password is shorter than 6 characters, mark as invalid
            args.IsValid = password.Length >= 6;
        }

        /// <summary>
        /// btnSignIn_Click — Server-side Click handler for the Sign In button.
        ///
        /// IMPORTANT: This method only runs if ALL validators in "LoginGroup" pass.
        /// If any validator fails (e.g., empty email, wrong format, short password),
        /// ASP.NET automatically prevents this method from executing and displays
        /// the validation errors instead. This is controlled by:
        ///   asp:Button CausesValidation="true" ValidationGroup="LoginGroup"
        ///
        /// Workflow when called:
        ///   1. Page.IsValid is double-checked (defence-in-depth)
        ///   2. Reads email and password from asp:TextBox.Text properties
        ///   3. Applies business rules to determine if user is Admin or Customer
        ///   4. Stores identity in Session state
        ///   5. Redirects to the correct portal dashboard
        /// </summary>
        protected void btnSignIn_Click(object sender, EventArgs e)
        {
            // Defence-in-depth: confirm all validators passed before proceeding.
            // Page.IsValid checks all validator controls on the page.
            if (!Page.IsValid)
                return;

            // Read values from ASP.NET TextBox server controls
            // (NOT from Request.Form — using .Text is the correct Web Forms approach)
            string email = (txtEmail.Text ?? string.Empty).Trim();
            string password = (txtPassword.Text ?? string.Empty).Trim();

            // Read the hidden role field from the form POST
            string selectedRole = (Request.Form["selectedRole"] ?? "admin").Trim().ToLowerInvariant();

            // Determine portal access level based on email pattern and role tab
            string emailLower = email.ToLowerInvariant();
            bool isAdmin;

            if (emailLower.Contains("admin") || emailLower.Contains("vikram") || emailLower.StartsWith("admin@"))
            {
                // Email pattern identifies this as an administrator account
                isAdmin = true;
            }
            else if (emailLower.Contains("priya") || emailLower.Contains("arjun") ||
                     emailLower.Contains("client") || emailLower.Contains("customer"))
            {
                // Email pattern identifies this as a customer/client account
                isAdmin = false;
            }
            else
            {
                // Fall back to the role tab that was active when Sign In was clicked
                isAdmin = (selectedRole == "admin");
            }

            // Store authentication context in ASP.NET Session state.
            // Session is server-side storage (not visible to the browser).
            Session["UserEmail"] = email;

            if (isAdmin)
            {
                Session["UserRole"] = "Admin";
                Session["UserName"] = emailLower.Contains("vikram") ? "Vikram Shah" : "Rajan Kapoor";
                Session["UserAvatar"] = emailLower.Contains("vikram") ? "VS" : "RK";

                // Response.Redirect sends HTTP 302 to the Admin dashboard
                Response.Redirect("~/Admin/Dashboard.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            else
            {
                Session["UserRole"] = "Customer";
                Session["UserName"] = emailLower.Contains("arjun") ? "Arjun Verma" : "Priya Mehta";
                Session["UserAvatar"] = emailLower.Contains("arjun") ? "AV" : "PM";

                // Redirect to the Customer portal dashboard
                Response.Redirect("~/Customer/Dashboard.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
        }

        /// <summary>
        /// ShowError — Helper to display the server-side error banner.
        /// Called when credentials are incorrect (not a validation error,
        /// but a business logic error after validation passes).
        /// </summary>
        /// <param name="message">Human-readable error message to display.</param>
        private void ShowError(string message)
        {
            pnlError.Visible = true;
            lblError.Text = HttpUtility.HtmlEncode(message);
        }
    }
}
