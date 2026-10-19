using System;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace merchandise.Admin
{
    /// <summary>
    /// Code-behind class for the SilverCore Executive Overview Dashboard page.
    /// Inherits from System.Web.UI.Page which provides the core ASP.NET request/response lifecycle.
    /// 
    /// Educational Notes for Academic Review:
    /// ----------------------------------------
    /// 1. Lifecycle Stage (Page_Load):
    ///    The Page_Load event fires after all child controls are initialized and view state is restored.
    ///    It is the canonical location to configure page-level properties, titles, and dynamic data bindings.
    /// 
    /// 2. Master Page Interaction:
    ///    In ASP.NET Web Forms, content pages communicate with their Master Page via:
    ///    - Master.FindControl("controlId") for loosely coupled control lookups.
    ///    - Dynamic property assignment to update global chrome such as topbar breadcrumbs and headers.
    /// 
    /// 3. IsPostBack Guard:
    ///    The !IsPostBack condition ensures that one-time initializations (e.g. initial title setup)
    ///    only execute on the initial HTTP GET request, avoiding redundant processing during AJAX or form postbacks.
    /// </summary>
    public partial class Dashboard : System.Web.UI.Page
    {
        /// <summary>
        /// Handles the Page Load lifecycle event.
        /// Configures page metadata, topbar literals on the Master Page, and initializes view properties.
        /// </summary>
        /// <param name="sender">The source of the event (Page instance).</param>
        /// <param name="e">Event data container.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            // Execute initialization only on the first page visit (HTTP GET), not during form submissions (HTTP POST)
            if (!IsPostBack)
            {
                InitializePageMetadata();
            }
        }

        /// <summary>
        /// Configures the browser document title and updates the master page topbar title and subtitle literals.
        /// 
        /// Explanation for Professor:
        /// By setting `this.Title`, ASP.NET dynamically populates the `<title>` tag inside the HTML `<head runat="server">`
        /// block defined in AdminMaster.Master. Furthermore, searching for `PageTitleLiteral` and `PageSubtitleLiteral`
        /// on the Master page allows content pages to customize the persistent top navigation bar without
        /// tightly coupling the class definitions.
        /// </summary>
        private void InitializePageMetadata()
        {
            // 1. Set the browser window / tab title
            this.Title = "Overview Dashboard | SilverCore";

            // 2. Dynamically bind the primary header in the AdminMaster topbar
            Literal litPageTitle = Master.FindControl("PageTitleLiteral") as Literal;
            if (litPageTitle != null)
            {
                litPageTitle.Text = "Overview Dashboard";
            }

            // 3. Dynamically bind the contextual greeting/subtitle in the AdminMaster topbar
            Literal litPageSubtitle = Master.FindControl("PageSubtitleLiteral") as Literal;
            if (litPageSubtitle != null)
            {
                litPageSubtitle.Text = "Welcome back, Rajan. Here's your business snapshot for today.";
            }
        }
    }
}
