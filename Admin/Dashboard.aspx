<%@ Page Title="Overview Dashboard | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="merchandise.Admin.Dashboard" %>

<%-- 
================================================================================
 SILVERCORE JEWELRY MANAGEMENT SYSTEM
 PAGE: Admin/Dashboard.aspx
 PURPOSE: Executive Overview Dashboard for SilverCore Administration.
          Displays real-time metal spot prices (Silver, Gold, Copper),
          key performance indicators (KPIs), analytical charts (Sales trend
          and Category mix), recent order activities, quick action shortcuts,
          and a live MCX commodity market ticker.
 DESIGN RATIONALE:
          - High-contrast visual hierarchy for at-a-glance business monitoring.
          - Responsive CSS grid layouts matching the SilverCore Design System.
          - Lightweight client-side chart integration via Chart.js.
================================================================================
--%>

<asp:Content ID="ContentHead" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        /* Additional page-specific responsive styling for quick-action anchors */
        .quick-action-link {
            text-decoration: none;
            color: inherit;
            display: block;
        }
    </style>
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- ========================================================================== -->
    <!-- SECTION 1: LIVE METAL PRICES ROW                                           -->
    <!-- Purpose: Gives bullion dealers real-time spot market pricing indicators    -->
    <!--          for Silver, Gold, and Copper to inform pricing and purchasing.    -->
    <!-- ========================================================================== -->
    <div class="metal-cards" aria-label="Real-time Metal Prices">
        
        <!-- CARD 1: SILVER SPOT PRICE -->
        <!-- Primary metal commodity for SilverCore operations -->
        <div class="metal-card">
            <div class="metal-header">
                <div>
                    <div class="metal-name">Silver</div>
                    <div class="metal-unit">Spot Price &bull; 999 Fine</div>
                </div>
                <!-- Pulsing green live indicator badge signifying an active market feed -->
                <span class="metal-badge live">
                    <span class="live-dot" aria-hidden="true"></span>LIVE
                </span>
            </div>
            <div class="metal-price">
                &#8377;88,420<span style="font-size: 14px; font-weight: 500; color: var(--text-secondary); margin-left: 2px;">/kg</span>
            </div>
            <div class="metal-change up">
                &uarr; +&#8377;1,220 vs yesterday
            </div>
        </div>

        <!-- CARD 2: GOLD SPOT PRICE -->
        <!-- Secondary metal benchmark for trading and cross-hedging -->
        <div class="metal-card">
            <div class="metal-header">
                <div>
                    <div class="metal-name">Gold</div>
                    <div class="metal-unit">Spot Price &bull; 24K 999</div>
                </div>
                <!-- Percentage change badge with positive trend indicator -->
                <span class="metal-badge up">&uarr; +0.86%</span>
            </div>
            <div class="metal-price">
                &#8377;73,840<span style="font-size: 14px; font-weight: 500; color: var(--text-secondary); margin-left: 2px;">/10g</span>
            </div>
            <div class="metal-change up">
                &uarr; +&#8377;630 vs yesterday
            </div>
        </div>

        <!-- CARD 3: COPPER SPOT PRICE -->
        <!-- Industrial alloy metal benchmark for manufacturing silverware and brass alloys -->
        <div class="metal-card">
            <div class="metal-header">
                <div>
                    <div class="metal-name">Copper</div>
                    <div class="metal-unit">Industrial Grade A</div>
                </div>
                <!-- Percentage change badge with negative trend indicator -->
                <span class="metal-badge down">&darr; -1.03%</span>
            </div>
            <div class="metal-price">
                &#8377;862<span style="font-size: 14px; font-weight: 500; color: var(--text-secondary); margin-left: 2px;">/kg</span>
            </div>
            <div class="metal-change down">
                &darr; -&#8377;9 vs yesterday
            </div>
        </div>

    </div><!-- End Metal Prices Row -->


    <!-- ========================================================================== -->
    <!-- SECTION 2: EXECUTIVE KPI METRICS (STATS ROW)                               -->
    <!-- Purpose: Summarizes high-level inventory holding, active customer orders,   -->
    <!--          and immediate fulfillment commitments for operations management.   -->
    <!-- ========================================================================== -->
    <div class="stats-row stats-row-3" aria-label="Key Performance Indicators">

        <!-- KPI 1: TOTAL SILVER STOCK -->
        <!-- Color coding: Blue border top denotes foundational physical asset valuation -->
        <div class="stat-card blue">
            <div class="stat-icon" style="background: var(--primary-light); color: var(--primary);">
                <!-- Unicode box-seam icon representing physical warehouse inventory -->
                &#128230;
            </div>
            <div class="stat-label">Total Silver Stock</div>
            <div class="stat-value blue">
                602 <span style="font-size: 18px; font-weight: 600;">kg</span>
            </div>
            <div class="stat-sub">
                <span style="color: var(--success); font-weight: 600;">&uarr; +3.2%</span> Across all categories
            </div>
        </div>

        <!-- KPI 2: ACTIVE ORDERS -->
        <!-- Color coding: Orange border top indicates active workflows needing attention -->
        <div class="stat-card orange">
            <div class="stat-icon" style="background: var(--orange-bg); color: var(--orange);">
                <!-- Shopping cart icon representing active buyer purchase commitments -->
                &#128722;
            </div>
            <div class="stat-label">Active Orders</div>
            <div class="stat-value orange">5</div>
            <div class="stat-sub">
                <span style="color: var(--warning); font-weight: 600;">+2</span> require action today
            </div>
        </div>

        <!-- KPI 3: PENDING DELIVERIES -->
        <!-- Color coding: Purple border top denotes logistics, transit, and supplier shipments -->
        <div class="stat-card purple">
            <div class="stat-icon" style="background: var(--purple-bg); color: var(--purple);">
                <!-- Delivery truck icon representing inbound/outbound transit shipments -->
                &#128666;
            </div>
            <div class="stat-label">Pending Deliveries</div>
            <div class="stat-value purple">4</div>
            <div class="stat-sub">
                Next: <strong>Aug 14</strong> &bull; GlobalSilver
            </div>
        </div>

    </div><!-- End KPI Stats Row -->


    <!-- ========================================================================== -->
    <!-- SECTION 3: ANALYTICAL VISUALIZATION (CHARTS ROW)                           -->
    <!-- Purpose: Graphic representation of annual financial trajectory and product  -->
    <!--          portfolio diversification. Initialized by ~/Scripts/silvercore.js  -->
    <!-- ========================================================================== -->
    <div class="charts-row" aria-label="Analytical Visualizations">

        <!-- LEFT CHART: SALES TREND (2026) -->
        <!-- Renders a responsive line chart plotting monthly revenue in Crores (INR) -->
        <div class="chart-card">
            <div class="chart-title">Sales Trend &ndash; 2026</div>
            <div class="chart-sub">Monthly bullion, jewelry, and silverware revenue trajectory in &#8377; Crores</div>
            <div style="position: relative; height: 200px; width: 100%;">
                <canvas id="salesChart" class="chart-container" aria-label="Sales Trend Chart" role="img"></canvas>
            </div>
        </div>

        <!-- RIGHT CHART: CATEGORY MIX -->
        <!-- Renders a horizontal bar chart displaying physical inventory weight by category -->
        <div class="chart-card">
            <div class="chart-title">Category Mix</div>
            <div class="chart-sub">Distribution of stock on hand across merchandise categories (kg)</div>
            <div style="position: relative; height: 200px; width: 100%;">
                <canvas id="categoryChart" class="chart-container" aria-label="Category Mix Chart" role="img"></canvas>
            </div>
        </div>

    </div><!-- End Charts Row -->


    <!-- ========================================================================== -->
    <!-- SECTION 4: OPERATIONAL ACTIVITY & ACTIONS (BOTTOM ROW)                     -->
    <!-- Purpose: Split layout containing recent orders for rapid audit on the left, -->
    <!--          and quick action triggers plus MCX spot ticker on the right.       -->
    <!-- ========================================================================== -->
    <div class="bottom-row" aria-label="Operational Activities and Actions">

        <!-- LEFT PANEL: RECENT ORDERS TABLE -->
        <!-- Provides direct insight into the 5 most recent sales orders and their statuses -->
        <div class="card">
            <div class="card-header">
                <div>
                    <h2 class="card-title" style="margin: 0;">Recent Orders</h2>
                    <div class="card-sub">Latest commercial client orders and fulfillment progress</div>
                </div>
                <!-- Navigation link to view the complete order book -->
                <a href="Orders.aspx" class="cell-link" style="font-size: 13px;" title="Navigate to full Orders page">View All &rarr;</a>
            </div>
            
            <div class="card-body" style="padding: 0;">
                <table class="data-table" aria-label="Recent Orders Summary Table">
                    <thead>
                        <tr>
                            <th scope="col">Order ID</th>
                            <th scope="col">Customer</th>
                            <th scope="col" style="text-align: right;">Amount</th>
                            <th scope="col" style="text-align: center;">Status</th>
                            <th scope="col" style="text-align: right;">Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <!-- ORDER ROW 1: Delivered status -->
                        <tr>
                            <td class="cell-primary">ORD-8841</td>
                            <td>
                                <div class="cell-primary">Priya Ornaments</div>
                                <div class="cell-secondary">Ahmedabad &bull; 925 Jewelry</div>
                            </td>
                            <td class="cell-amount" style="text-align: right;">&#8377;36,800</td>
                            <td style="text-align: center;">
                                <span class="badge badge-success">Delivered</span>
                            </td>
                            <td style="text-align: right;">
                                <a href="Orders.aspx?id=ORD-8841" class="cell-link" title="View details for ORD-8841">View</a>
                            </td>
                        </tr>

                        <!-- ORDER ROW 2: In Transit status -->
                        <tr>
                            <td class="cell-primary">ORD-8840</td>
                            <td>
                                <div class="cell-primary">S.K. Bullion Corp.</div>
                                <div class="cell-secondary">Mumbai &bull; 999 Fine Bars</div>
                            </td>
                            <td class="cell-amount" style="text-align: right;">&#8377;1,24,000</td>
                            <td style="text-align: center;">
                                <span class="badge badge-info">In Transit</span>
                            </td>
                            <td style="text-align: right;">
                                <a href="Orders.aspx?id=ORD-8840" class="cell-link" title="View details for ORD-8840">View</a>
                            </td>
                        </tr>

                        <!-- ORDER ROW 3: In Transit status -->
                        <tr>
                            <td class="cell-primary">ORD-8839</td>
                            <td>
                                <div class="cell-primary">Anand Jewellers</div>
                                <div class="cell-secondary">Surat &bull; Sterling Chains</div>
                            </td>
                            <td class="cell-amount" style="text-align: right;">&#8377;87,500</td>
                            <td style="text-align: center;">
                                <span class="badge badge-info">In Transit</span>
                            </td>
                            <td style="text-align: right;">
                                <a href="Orders.aspx?id=ORD-8839" class="cell-link" title="View details for ORD-8839">View</a>
                            </td>
                        </tr>

                        <!-- ORDER ROW 4: Pending status -->
                        <tr>
                            <td class="cell-primary">ORD-8838</td>
                            <td>
                                <div class="cell-primary">Nakoda Silver</div>
                                <div class="cell-secondary">Rajkot &bull; Silver Utensils</div>
                            </td>
                            <td class="cell-amount" style="text-align: right;">&#8377;56,400</td>
                            <td style="text-align: center;">
                                <span class="badge badge-warning">Pending</span>
                            </td>
                            <td style="text-align: right;">
                                <a href="Orders.aspx?id=ORD-8838" class="cell-link" title="View details for ORD-8838">View</a>
                            </td>
                        </tr>

                        <!-- ORDER ROW 5: Delivered status -->
                        <tr>
                            <td class="cell-primary">ORD-8837</td>
                            <td>
                                <div class="cell-primary">Heritage Silverware</div>
                                <div class="cell-secondary">Jaipur &bull; Tea Service &amp; Bowls</div>
                            </td>
                            <td class="cell-amount" style="text-align: right;">&#8377;22,100</td>
                            <td style="text-align: center;">
                                <span class="badge badge-success">Delivered</span>
                            </td>
                            <td style="text-align: right;">
                                <a href="Orders.aspx?id=ORD-8837" class="cell-link" title="View details for ORD-8837">View</a>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div><!-- End Recent Orders Panel -->


        <!-- RIGHT PANEL: QUICK ACTIONS & MCX MARKET TICKER -->
        <!-- Accelerates frequent administrator tasks and displays the live MCX commodity feed -->
        <div style="display: flex; flex-direction: column; gap: 16px;">
            
            <!-- QUICK ACTIONS CARD -->
            <div class="card">
                <div class="card-header">
                    <div>
                        <h2 class="card-title" style="margin: 0;">Quick Actions</h2>
                        <div class="card-sub">Frequent administrative workflows</div>
                    </div>
                </div>
                <div class="card-body">
                    <!-- 2x2 Grid of administrative workflow shortcuts -->
                    <div class="quick-actions-grid">
                        
                        <!-- ACTION 1: Add New Stock -->
                        <a href="Inventory.aspx" class="quick-action-link" title="Jump to Inventory to record new bullion or jewelry stock">
                            <div class="quick-action-btn">
                                <div class="qa-icon" aria-hidden="true">&#43;</div>
                                <div>
                                    <div class="qa-title">+ Add New Stock</div>
                                    <div class="qa-sub">Register SKU or ingot</div>
                                </div>
                            </div>
                        </a>

                        <!-- ACTION 2: Create Invoice -->
                        <a href="Invoices.aspx" class="quick-action-link" title="Generate GST-compliant tax invoice">
                            <div class="quick-action-btn">
                                <div class="qa-icon" aria-hidden="true">&#128196;</div>
                                <div>
                                    <div class="qa-title">Create Invoice</div>
                                    <div class="qa-sub">Tax invoice &amp; billing</div>
                                </div>
                            </div>
                        </a>

                        <!-- ACTION 3: Log Delivery -->
                        <a href="Deliveries.aspx" class="quick-action-link" title="Track or dispatch courier and vault delivery">
                            <div class="quick-action-btn">
                                <div class="qa-icon" aria-hidden="true">&#128666;</div>
                                <div>
                                    <div class="qa-title">Log Delivery</div>
                                    <div class="qa-sub">Dispatch &amp; tracking</div>
                                </div>
                            </div>
                        </a>

                        <!-- ACTION 4: Add Customer -->
                        <a href="Customers.aspx" class="quick-action-link" title="Onboard new jeweler or retail client">
                            <div class="quick-action-btn">
                                <div class="qa-icon" aria-hidden="true">&#128100;</div>
                                <div>
                                    <div class="qa-title">Add Customer</div>
                                    <div class="qa-sub">Client onboarding</div>
                                </div>
                            </div>
                        </a>

                    </div><!-- End Quick Actions Grid -->
                </div>
            </div><!-- End Quick Actions Card -->


            <!-- MCX SILVER COMMODITY TICKER BAR -->
            <!-- Real-time Multi Commodity Exchange (MCX) benchmark price widget -->
            <div class="mcx-ticker" role="region" aria-label="MCX Silver Market Ticker">
                <div>
                    <div class="mcx-label">MCX Silver Spot (1 kg)</div>
                    <div class="mcx-price">&#8377;88,420<span style="font-size: 13px; font-weight: 500; color: #94a3b8; margin-left: 2px;">/kg</span></div>
                </div>
                <div class="mcx-right">
                    <!-- Live pulsing tag -->
                    <div class="mcx-live">
                        <span class="live-dot" aria-hidden="true"></span>LIVE
                    </div>
                    <!-- Absolute and percentage price movement vs previous close -->
                    <div class="mcx-change">+&#8377;1,240 (+1.4%)</div>
                </div>
            </div><!-- End MCX Ticker -->

        </div><!-- End Right Panel -->

    </div><!-- End Bottom Row -->

</asp:Content>
