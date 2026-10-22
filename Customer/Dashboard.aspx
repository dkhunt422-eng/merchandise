<%@ Page Title="My Dashboard | SilverCore Customer Portal" Language="C#" MasterPageFile="~/Customer/CustomerMaster.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="merchandise.Customer.Dashboard" %>

<%-- 
    ========================================================================
    SILVERCORE CLIENT COMMERCE PLATFORM - CUSTOMER DASHBOARD
    ========================================================================
    File: Customer/Dashboard.aspx
    Purpose: Central landing portal for authenticated wholesale jewellery clients.
             Provides immediate visibility into account status, procurement spend trends,
             order fulfillment history, and active balance due alerts.
    Key Sections:
      1. Welcome Hero Banner: Personalized greeting with company name and location.
      2. 4 Stat KPI Cards: Total Orders, Lifetime Purchases, Outstanding Balance, and In Transit shipments.
      3. Bottom 2-Column Analytical Layout:
         - Left Column: Spend History canvas powered by Chart.js (monthly procurement curve).
         - Right Column: Recent Orders ledger with quick status badges and an outstanding debt alert card.
    ========================================================================
--%>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <%-- Page-specific CSS enhancements for dashboard grid layout --%>
    <style>
        /* Responsive two-column split for analytical chart and order ledger */
        .dashboard-split-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            align-items: start;
        }
        @media (max-width: 992px) {
            .dashboard-split-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">
    
    <%-- ==================================================================== --%>
    <%-- SECTION 1: WELCOME HERO BANNER                                       --%>
    <%-- Description: Personalized greeting block featuring the client's     --%>
    <%--              primary contact name, verified business name & city.    --%>
    <%-- ==================================================================== --%>
    <!-- WELCOME BANNER: Displays client identity and authenticated enterprise context -->
    <div class="welcome-banner">
        <div class="welcome-sub">Welcome back,</div>
        <div class="welcome-name">Priya &#128075;</div>
        <div class="welcome-company">Priya Ornaments Pvt Ltd &middot; Mumbai</div>
    </div>

    <%-- ==================================================================== --%>
    <%-- SECTION 2: STATS KPI SUMMARY ROW                                     --%>
    <%-- Description: 4 responsive metric tiles highlighting procurement volume--%>
    <%--              lifetime spend, unpaid balance, and in-transit orders.  --%>
    <%-- ==================================================================== --%>
    <!-- STATS CARDS: Highlights 4 key performance indicators for the authenticated client -->
    <div class="stats-row">
        <!-- Stat Card 1: Total Orders (Blue Accent) -->
        <div class="stat-card blue">
            <div class="stat-label">Total Orders</div>
            <div class="stat-value blue">6</div>
            <div class="stat-sub">6 delivered</div>
        </div>

        <!-- Stat Card 2: Total Spend (Teal Accent) -->
        <div class="stat-card teal">
            <div class="stat-label">Total Spend</div>
            <div class="stat-value" style="color: #06b6d4;">&#8377;3.20 L</div>
            <div class="stat-sub">Lifetime purchases</div>
        </div>

        <!-- Stat Card 3: Outstanding Balance (Red Accent - Urgent Action) -->
        <div class="stat-card red">
            <div class="stat-label">Outstanding Balance</div>
            <div class="stat-value red">&#8377;124K</div>
            <div class="stat-sub">Payment due</div>
        </div>

        <!-- Stat Card 4: In Transit (Muted Accent - No Pending Shipments) -->
        <div class="stat-card">
            <div class="stat-label">In Transit</div>
            <div class="stat-value" style="color: #94a3b8;">0</div>
            <div class="stat-sub">No active shipments</div>
        </div>
    </div>

    <%-- ==================================================================== --%>
    <%-- SECTION 3: BOTTOM ANALYTICAL & ORDERS GRID                           --%>
    <%-- Description: 2-column layout pairing a Chart.js spend trend canvas    --%>
    <%--              with recent order fulfillment logs and payment notices. --%>
    <%-- ==================================================================== --%>
    <div class="dashboard-split-grid">
        
        <!-- LEFT COLUMN: Spend History Card (Chart.js Visualization) -->
        <!-- SPEND HISTORY: Visualizes the client's monthly procurement expenditures over the last 6 months -->
        <div class="card">
            <div class="card-header">
                <div>
                    <h2 class="card-title" style="margin: 0; font-size: 15px;">Spend History</h2>
                    <div class="card-sub">Procurement trend across the last 6 billing cycles</div>
                </div>
                <!-- Timeframe indicator badge -->
                <span class="badge badge-teal">Feb &ndash; Jul 2026</span>
            </div>
            <div class="card-body">
                <!-- Canvas target for Chart.js initialization inside silvercore.js (initCustomerChart) -->
                <div class="chart-container" style="height: 260px;">
                    <canvas id="spendChart" class="chart-container"></canvas>
                </div>
            </div>
        </div>

        <!-- RIGHT COLUMN: Recent Orders Ledger & Outstanding Debt Alert -->
        <!-- RECENT ORDERS: Tabular view of the client's 5 most recent transactions -->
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
                            <th style="text-align: right;">AMOUNT</th>
                            <th style="text-align: center;">STATUS</th>
                        </tr>
                    </thead>
                    <tbody>
                        <!-- ORDER 1: ORD-8841 (2026-07-28 - &#8377;35,800) -->
                        <tr>
                            <td><span class="cell-primary font-semibold">ORD-8841</span></td>
                            <td class="text-secondary">2026-07-28</td>
                            <td style="text-align: right;" class="cell-amount">&#8377;35,800</td>
                            <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                        </tr>

                        <!-- ORDER 2: ORD-8762 (2026-07-10 - &#8377;58,400) -->
                        <tr>
                            <td><span class="cell-primary font-semibold">ORD-8762</span></td>
                            <td class="text-secondary">2026-07-10</td>
                            <td style="text-align: right;" class="cell-amount">&#8377;58,400</td>
                            <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                        </tr>

                        <!-- ORDER 3: ORD-8690 (2026-06-24 - &#8377;46,200) -->
                        <tr>
                            <td><span class="cell-primary font-semibold">ORD-8690</span></td>
                            <td class="text-secondary">2026-06-24</td>
                            <td style="text-align: right;" class="cell-amount">&#8377;46,200</td>
                            <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                        </tr>

                        <!-- ORDER 4: ORD-8601 (2026-06-05 - &#8377;77,800) -->
                        <tr>
                            <td><span class="cell-primary font-semibold">ORD-8601</span></td>
                            <td class="text-secondary">2026-06-05</td>
                            <td style="text-align: right;" class="cell-amount">&#8377;77,800</td>
                            <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                        </tr>

                        <!-- ORDER 5: ORD-8512 (2026-05-18 - &#8377;38,400) -->
                        <tr>
                            <td><span class="cell-primary font-semibold">ORD-8512</span></td>
                            <td class="text-secondary">2026-05-18</td>
                            <td style="text-align: right;" class="cell-amount">&#8377;38,400</td>
                            <td style="text-align: center;"><span class="badge badge-success">Delivered</span></td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <!-- OUTSTANDING BALANCE ALERT BOX: Informs client of pending billing obligations -->
            <!-- OUTSTANDING ALERT: Attention-demanding notice for overdue receivables -->
            <div style="padding: 16px;">
                <div class="outstanding-alert">
                    <div>
                        <div class="outstanding-alert-text">&#9888; Outstanding Balance Notice</div>
                        <div class="outstanding-alert-sub">Payment due for Invoice INV-1004 &middot; Immediate settlement required</div>
                    </div>
                    <div class="outstanding-alert-amount">&#8377;124K</div>
                </div>
            </div>

        </div>

    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
    <%-- ==================================================================== --%>
    <%-- SECTION 4: CLIENT-SIDE CHART INITIALIZATION HOOK                     --%>
    <%-- Description: silvercore.js automatically binds initCustomerChart on  --%>
    <%--              DOMContentLoaded. We include a safeguard here.        --%>
    <%-- ==================================================================== --%>
    <script>
        // Safeguard chart initialization: In the event DOMContentLoaded fired prior to dynamic injection
        document.addEventListener('DOMContentLoaded', function () {
            if (typeof initCustomerChart === 'function') {
                initCustomerChart();
            }
        });
    </script>
</asp:Content>
