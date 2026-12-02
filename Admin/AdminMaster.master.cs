using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using merchandise.Data;

namespace merchandise.Admin
{
    /// <summary>
    /// AdminMaster: Code-behind class for the Merchant Administration Portal Master Page.
    /// In ASP.NET Web Forms architecture, Master Pages act as reusable layout templates
    /// that encapsulate common visual components (navigation drawers, headers, and footer scripts).
    /// Content pages (.aspx) merge their unique controls into the ContentPlaceHolders defined here.
    /// </summary>
    public partial class AdminMaster : MasterPage
    {
        // -----------------------------------------------------------------------
        // PROTECTED FIELD DECLARATIONS
        // In ASP.NET Web Forms, server controls defined in .Master markup with
        // runat="server" are normally declared in an auto-generated .designer.cs file.
        // Since we are not using designer files here, we declare them manually.
        // The ASP.NET runtime binds these fields to the actual control objects at runtime.
        // -----------------------------------------------------------------------

        /// <summary>Bound to: &lt;asp:Literal ID="PageTitleLiteral" runat="server" /&gt; in AdminMaster.Master</summary>
        protected Literal PageTitleLiteral;

        /// <summary>Bound to: &lt;asp:Literal ID="PageSubtitleLiteral" runat="server" /&gt; in AdminMaster.Master</summary>
        protected Literal PageSubtitleLiteral;

        /// <summary>Live session operator identity displayed in the sidebar footer.</summary>
        public string ActiveUserName => HttpUtility.HtmlEncode(Session["UserName"] as string ?? "Rajan Kapoor");
        public string ActiveUserRole => HttpUtility.HtmlEncode(Session["UserRole"] as string ?? "Admin");
        public string ActiveUserAvatar => HttpUtility.HtmlEncode(Session["UserAvatar"] as string ?? "RK");

        /// <summary>Live low-stock &amp; overdue invoice alerts for the topbar bell menu.</summary>
        public List<NotificationDto> AdminAlerts { get; private set; } = new List<NotificationDto>();

        /// <summary>
        /// PageTitle: Public property enabling child pages to set or retrieve the primary page heading.
        /// Child pages can set this during their Page_Load event via:
        /// ((AdminMaster)Master).PageTitle = "Inventory Management";
        /// </summary>
        public string PageTitle
        {
            get { return PageTitleLiteral != null ? PageTitleLiteral.Text : string.Empty; }
            set { if (PageTitleLiteral != null) PageTitleLiteral.Text = value; }
        }

        /// <summary>
        /// PageSubtitle: Public property allowing child pages to display contextual explanatory subtitles
        /// directly below the primary heading in the sticky topbar.
        /// </summary>
        public string PageSubtitle
        {
            get { return PageSubtitleLiteral != null ? PageSubtitleLiteral.Text : string.Empty; }
            set { if (PageSubtitleLiteral != null) PageSubtitleLiteral.Text = value; }
        }

        /// <summary>
        /// Page_Load: Standard ASP.NET lifecycle event handler triggered when the Master Page loads.
        /// Since MasterPage Page_Load executes after the child Page_Load, common layout initialization
        /// and default authentication/role verification can be performed here.
        /// </summary>
        /// <param name="sender">The source of the event (this MasterPage).</param>
        /// <param name="e">Event arguments containing execution context.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            // Optional: Set default header text if the child page hasn't supplied custom values
            if (string.IsNullOrEmpty(PageTitleLiteral.Text))
            {
                PageTitleLiteral.Text = Page.Title ?? "SilverCore Admin";
            }

            // Populate real-time operational alerts from SilverCoreDB for the notification bell
            try
            {
                AdminAlerts = SilverCoreRepository.GetAdminNotifications();
            }
            catch
            {
                AdminAlerts = new List<NotificationDto>();
            }
        }

        /// <summary>
        /// GetNavClass: Evaluates the currently executing page URL against a provided page name.
        /// Returns the CSS class "active" if the current route matches the menu item,
        /// which triggers the active visual state (border accent and highlighted background) in site.css.
        /// </summary>
        /// <param name="pageName">The keyword or file name to match (e.g., "Dashboard", "Inventory").</param>
        /// <returns>String "active" if current execution path matches, otherwise empty string.</returns>
        protected string GetNavClass(string pageName)
        {
            // Request.AppRelativeCurrentExecutionFilePath returns paths like "~/Admin/Dashboard.aspx"
            string path = Request.AppRelativeCurrentExecutionFilePath ?? string.Empty;
            
            // Perform case-insensitive comparison to ensure robust route highlighting
            if (path.IndexOf(pageName, StringComparison.OrdinalIgnoreCase) >= 0)
            {
                return "active";
            }
            
            return string.Empty;
        }
    }
}
