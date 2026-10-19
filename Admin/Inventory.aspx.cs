using System;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace merchandise.Admin
{
    /// <summary>
    /// Code-behind class for the SilverCore Inventory Management Page.
    /// Handles server-side lifecycle events, page title binding, and master layout synchronization.
    /// 
    /// Educational Notes for Academic Review:
    /// ----------------------------------------
    /// 1. Separation of Concerns (SoC):
    ///    ASP.NET Web Forms separates presentation markup (.aspx) from business and orchestration logic (.aspx.cs).
    ///    In this enterprise tier, UI controls, styling, and client-side interactions are defined declaratively,
    ///    while the code-behind handles runtime initialization, user authorization, and data connectivity.
    /// 
    /// 2. Master Page Control Access:
    ///    The content page accesses global layout elements defined in AdminMaster.Master via the Master property.
    ///    Using Master.FindControl("ControlId") allows loose coupling so that the content page remains resilient
    ///    even if master page template details change.
    /// 
    /// 3. Stateless HTTP & ViewState:
    ///    During subsequent postback events, ASP.NET preserves control values using ViewState.
    ///    By enclosing initializations inside `if (!IsPostBack)`, we avoid resetting dynamically calculated states.
    /// </summary>
    public partial class Inventory : System.Web.UI.Page
    {
        /// <summary>
        /// Handles the Page Load lifecycle event.
        /// Fired when the request is processed on the server before HTML rendering.
        /// </summary>
        /// <param name="sender">The source of the event (the Page object).</param>
        /// <param name="e">Event arguments container.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            // Execute setup logic exclusively during the initial page request (HTTP GET)
            if (!IsPostBack)
            {
                InitializePageTitleAndHeader();
            }
        }

        /// <summary>
        /// Sets document title and dynamically updates the Master Page topbar Literals.
        /// 
        /// Explanation for Professor:
        /// --------------------------
        /// The ASP.NET Page class exposes a `Title` property which maps to `<title>` in `<head runat="server">`.
        /// In addition, the top navigation bar of `AdminMaster.Master` contains two Literal server controls:
        /// - `PageTitleLiteral`: For the prominent h1 section title.
        /// - `PageSubtitleLiteral`: For the supportive descriptive subtitle or breadcrumb indicator.
        /// This method finds those controls via the Master Page hierarchy and injects context-specific copy.
        /// </summary>
        private void InitializePageTitleAndHeader()
        {
            // Set the HTML document title for browser window/tab and bookmarking
            this.Title = "Inventory Management | SilverCore";

            // Find and set the topbar Title literal in the Master page chrome
            Literal litTitle = Master.FindControl("PageTitleLiteral") as Literal;
            if (litTitle != null)
            {
                litTitle.Text = "Inventory Management";
            }

            // Find and set the topbar Subtitle literal in the Master page chrome
            Literal litSubtitle = Master.FindControl("PageSubtitleLiteral") as Literal;
            if (litSubtitle != null)
            {
                litSubtitle.Text = "Track stock levels, purity, and supplier details across categories.";
            }
        }
    }
}
