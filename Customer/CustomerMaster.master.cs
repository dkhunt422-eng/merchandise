using System;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using merchandise.Data;

namespace merchandise.Customer
{
    /// <summary>
    /// CustomerMaster: Code-behind class for the SilverCore Client Portal Master Page.
    /// Manages the layout scaffolding for authenticated client accounts (jewelers, bullion dealers,
    /// and retail customers). It dynamically tracks the active navigation tab and binds page titles.
    /// </summary>
    public partial class CustomerMaster : MasterPage
    {
        // -----------------------------------------------------------------------
        // PROTECTED FIELD DECLARATIONS
        // Manually declared because no .designer.cs file is used.
        // The ASP.NET runtime binds these to controls in CustomerMaster.Master at runtime.
        // -----------------------------------------------------------------------

        /// <summary>Bound to: &lt;asp:Literal ID="PageTitleLiteral" runat="server" /&gt; in CustomerMaster.Master</summary>
        protected Literal PageTitleLiteral;

        public string ActiveUserName => HttpUtility.HtmlEncode(Session["UserName"] as string ?? "Priya Mehta");
        public string ActiveUserAvatar => HttpUtility.HtmlEncode(Session["UserAvatar"] as string ?? "PM");

        public SpotRateDto GoldRate { get; private set; }
        public SpotRateDto CopperRate { get; private set; }

        /// <summary>
        /// PageTitle: Exposes a strongly-typed string property allowing child customer pages
        /// to programmatically assign the header title displayed on the left side of the topbar.
        /// Usage in child page: ((CustomerMaster)Master).PageTitle = "Place New Order";
        /// </summary>
        public string PageTitle
        {
            get { return PageTitleLiteral != null ? PageTitleLiteral.Text : string.Empty; }
            set { if (PageTitleLiteral != null) PageTitleLiteral.Text = value; }
        }

        /// <summary>
        /// Page_Load: Master Page initialization event.
        /// Executes during the standard ASP.NET page rendering pipeline. Sets a sensible default title
        /// if one has not already been assigned by the child page.
        /// </summary>
        /// <param name="sender">The source of the event.</param>
        /// <param name="e">Event data.</param>
        protected void Page_Load(object sender, EventArgs e)
        {
            if (string.IsNullOrEmpty(PageTitleLiteral.Text))
            {
                PageTitleLiteral.Text = Page.Title ?? "Customer Portal";
            }

            try
            {
                var rates = SilverCoreRepository.GetSpotRates();
                GoldRate = rates.FirstOrDefault(r => r.Metal.Equals("GOLD", StringComparison.OrdinalIgnoreCase));
                CopperRate = rates.FirstOrDefault(r => r.Metal.Equals("COPPER", StringComparison.OrdinalIgnoreCase));
            }
            catch
            {
                // Keep safe null fallback if DB offline
            }
        }

        /// <summary>
        /// GetNavClass: Compares the executing request URL with the specified page token.
        /// If a match is found, returns the CSS class name "active" to trigger the visual
        /// selection indicator in the sidebar navigation menu.
        /// </summary>
        /// <param name="pageName">Target page name segment (e.g., "Dashboard", "MyOrders", "PlaceOrder", "MyAccount").</param>
        /// <returns>"active" if the current route matches; otherwise, an empty string.</returns>
        protected string GetNavClass(string pageName)
        {
            string path = Request.AppRelativeCurrentExecutionFilePath ?? string.Empty;
            if (path.IndexOf(pageName, StringComparison.OrdinalIgnoreCase) >= 0)
            {
                return "active";
            }
            return string.Empty;
        }
    }
}
