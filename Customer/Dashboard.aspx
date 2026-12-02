<%@ Page Title="My Dashboard | SilverCore Customer Portal" Language="C#" MasterPageFile="~/Customer/CustomerMaster.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="merchandise.Customer.Dashboard" %>
<%@ Import Namespace="merchandise.Data" %>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">

    <!-- SECTION 1: WELCOME HERO BANNER -->
    <div class="welcome-banner">
        <div class="welcome-sub">Welcome back,</div>
        <div class="welcome-name"><%= Server.HtmlEncode(ClientFirstName) %></div>
        <div class="welcome-company"><%= Server.HtmlEncode(CompanyName) %> &middot; <%= Server.HtmlEncode(City) %></div>
    </div>

    <!-- SECTION 2: STATS KPI SUMMARY ROW -->
    <div class="stats-row">
        <div class="stat-card blue">
            <div class="stat-label">Total Orders</div>
            <div class="stat-value blue"><%= TotalOrders %></div>
            <div class="stat-sub"><%= DeliveredOrders %> delivered</div>
        </div>

        <div class="stat-card teal">
            <div class="stat-label">Total Spend</div>
            <div class="stat-value" style="color: #06b6d4;">&#8377;<%= TotalSpendCompact %></div>
            <div class="stat-sub">Lifetime purchases</div>
        </div>

        <div class="stat-card red">
            <div class="stat-label">Outstanding Balance</div>
            <div class="stat-value <%= OutstandingAmount > 0 ? "red" : "green" %>">&#8377;<%= OutstandingCompact %></div>
            <div class="stat-sub"><%= OutstandingAmount > 0 ? "Payment due" : "All dues settled" %></div>
        </div>

        <div class="stat-card">
            <div class="stat-label">In Transit</div>
            <div class="stat-value" style="color: <%= InTransitOrders > 0 ? "var(--primary)" : "#94a3b8" %>;"><%= InTransitOrders %></div>
            <div class="stat-sub"><%= InTransitOrders > 0 ? "Active vault shipments" : "No active shipments" %></div>
        </div>
    </div>

    <!-- SECTION 3: RECENT ORDERS & OUTSTANDING NOTICES -->
    <div class="card">
        <div class="card-header">
            <div>
                <h2 class="card-title" style="margin: 0; font-size: 15px;">Recent Orders</h2>
                <div class="card-sub">Tracking latest wholesale silver dispatches</div>
            </div>
            <a href="<%: ResolveUrl("~/Customer/MyOrders.aspx") %>" class="view-all-link">View All &rarr;</a>
        </div>
        
        <div class="card-body" style="padding: 0;">
            <table class="data-table" id="customer-recent-orders-table">
                <thead>
                    <tr>
                        <th style="width: 120px;">ORDER ID</th>
                        <th>DATE</th>
                        <th>DESCRIPTION</th>
                        <th style="text-align: right;">AMOUNT</th>
                        <th style="text-align: center;">STATUS</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (RecentOrders.Count == 0) { %>
                    <tr>
                        <td colspan="5" style="text-align:center;color:var(--text-muted);padding:24px;">
                            No orders placed yet. <a href="<%: ResolveUrl("~/Customer/PlaceOrder.aspx") %>">Place your first order &rarr;</a>
                        </td>
                    </tr>
                    <% } else { foreach (var o in RecentOrders) { %>
                    <tr>
                        <td><a href="<%: ResolveUrl("~/Customer/MyOrders.aspx") %>" class="cell-primary font-semibold" style="text-decoration:none;"><%= Server.HtmlEncode(o.OrderNumber) %></a></td>
                        <td class="text-secondary"><%= o.OrderDate.ToString("yyyy-MM-dd") %></td>
                        <td><%= Server.HtmlEncode(o.Description) %></td>
                        <td style="text-align: right;" class="cell-amount">&#8377;<%= SilverCoreRepository.FormatInr(o.TotalAmount) %></td>
                        <td style="text-align: center;"><span class="badge <%= o.FulfillmentBadgeClass %>"><%= Server.HtmlEncode(o.FulfillmentStatus) %></span></td>
                    </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>

        <% if (OutstandingAmount > 0) { %>
        <div style="padding: 16px;">
            <div class="outstanding-alert">
                <div>
                    <div class="outstanding-alert-text">&#9888; Outstanding Balance Notice</div>
                    <div class="outstanding-alert-sub">Pending ledger balance across open invoices &middot; Settlement due</div>
                </div>
                <div class="outstanding-alert-amount">&#8377;<%= OutstandingCompact %></div>
            </div>
        </div>
        <% } %>
    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
</asp:Content>
