<%@ Page Title="Inventory Management | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Inventory.aspx.cs" Inherits="merchandise.Admin.Inventory" %>

<%-- 
================================================================================
 SILVERCORE JEWELRY MANAGEMENT SYSTEM
 PAGE: Admin/Inventory.aspx
 PURPOSE: Comprehensive Inventory, Stock Control, and Workshop Manufacturing Tracking.
          Provides bullion and jewelry merchants with SKU tracking, stock level KPIs,
          real-time search and multi-criteria filtering, inventory valuation,
          and specialized workshop manufacturing details (Tuch, Fine weight, Labour).
 DESIGN RATIONALE:
          - Responsive tabular display with purity badges and stock condition alerts.
          - Interactive Bootstrap 5 modals for Item Registration and Editing.
          - Built-in workshop manufacturing calculation fields for Indian bullion trade (Aapel/Aavel/Tuch).
================================================================================
--%>

<asp:Content ID="ContentHead" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        /* Table badge adjustments for stock inventory */
        .table-action-btn {
            padding: 4px 8px;
            font-size: 11.5px;
            font-weight: 600;
            border-radius: var(--radius-sm);
            border: 1px solid var(--border);
            background: #fff;
            color: var(--text-secondary);
            cursor: pointer;
            transition: all var(--transition);
        }
        .table-action-btn:hover {
            border-color: var(--primary);
            color: var(--primary);
            background: var(--primary-light);
        }
    </style>
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- ========================================================================== -->
    <!-- SECTION 1: INVENTORY KPI STATS ROW (4 CARDS)                               -->
    <!-- Purpose: Gives immediate insight into SKU diversity, stock availability,    -->
    <!--          depletion warnings, and total capitalized inventory value.        -->
    <!-- ========================================================================== -->
    <div class="stats-row" aria-label="Inventory Key Performance Indicators">

        <!-- KPI 1: TOTAL SKUS -->
        <!-- Blue theme: Represents the breadth of distinct items tracked in the catalog -->
        <div class="stat-card blue">
            <div class="stat-icon" style="background: var(--primary-light); color: var(--primary);">
                <!-- Barcode / Stock catalog icon -->
                &#128196;
            </div>
            <div class="stat-label">Total SKUs</div>
            <div class="stat-value blue">10</div>
            <div class="stat-sub">Across 5 product categories</div>
        </div>

        <!-- KPI 2: IN STOCK -->
        <!-- Green theme: Indicates healthy supply ready for immediate sale or dispatch -->
        <div class="stat-card green">
            <div class="stat-icon" style="background: var(--success-bg); color: var(--success);">
                <!-- Checkmark icon for healthy inventory status -->
                &#9989;
            </div>
            <div class="stat-label">In Stock</div>
            <div class="stat-value green">7</div>
            <div class="stat-sub">Healthy warehouse reserves</div>
        </div>

        <!-- KPI 3: LOW / OUT OF STOCK -->
        <!-- Orange/Amber theme: Critical threshold alert requiring procurement or casting -->
        <div class="stat-card orange">
            <div class="stat-icon" style="background: var(--warning-bg); color: var(--warning);">
                <!-- Warning triangle icon for low stock reordering -->
                &#9888;
            </div>
            <div class="stat-label">Low / Out</div>
            <div class="stat-value orange">3</div>
            <div class="stat-sub">2 Low Stock &bull; 1 Out of Stock</div>
        </div>

        <!-- KPI 4: TOTAL INVENTORY VALUE -->
        <!-- Purple theme: Asset valuation based on current quantity and price per unit -->
        <div class="stat-card purple">
            <div class="stat-icon" style="background: var(--purple-bg); color: var(--purple);">
                <!-- Currency symbol representing capitalized stock wealth -->
                &#8377;
            </div>
            <div class="stat-label">Total Value</div>
            <div class="stat-value purple">&#8377;3.20 L</div>
            <div class="stat-sub">Estimated liquid market value</div>
        </div>

    </div><!-- End KPI Stats Row -->


    <!-- ========================================================================== -->
    <!-- SECTION 2: INVENTORY TABLE CONTAINER & CONTROLS                            -->
    <!-- Purpose: Encloses the search toolbar, date range filters, and master grid.  -->
    <!-- ========================================================================== -->
    <div class="data-table-wrap">

        <!-- ---------------------------------------------------------------------- -->
        <!-- SUBSECTION 2A: TABLE TOOLBAR                                           -->
        <!-- Search input, Category filter, Purity filter, and "+ Add New Item" CTA -->
        <!-- ---------------------------------------------------------------------- -->
        <div class="table-toolbar" role="search" aria-label="Inventory Table Filters">
            <div style="display: flex; align-items: center; gap: 12px; flex-wrap: wrap; flex: 1;">
                
                <!-- Search input wired up to client-side filterTable in silvercore.js -->
                <div class="search-input-wrap" style="width: 250px;">
                    <span class="search-icon" aria-hidden="true">&#128269;</span>
                    <input type="text" id="inv-search" placeholder="Search SKU, name, purity..." 
                           aria-label="Search Inventory by SKU or name" />
                </div>

                <!-- Category Dropdown Filter -->
                <select id="inv-cat-filter" class="form-control" style="width: 160px;" onchange="applyDropdownFilters()" aria-label="Filter by Category">
                    <option value="All">All Categories</option>
                    <option value="Bullion">Bullion</option>
                    <option value="Jewelry">Jewelry</option>
                    <option value="Utensils">Utensils</option>
                    <option value="Coins">Coins</option>
                    <option value="Granules">Granules</option>
                </select>

                <!-- Purity Dropdown Filter -->
                <select id="inv-purity-filter" class="form-control" style="width: 160px;" onchange="applyDropdownFilters()" aria-label="Filter by Purity">
                    <option value="All">All Purities</option>
                    <option value="999 Fine">999 Fine</option>
                    <option value="925 Sterling">925 Sterling</option>
                    <option value="800 Silver">800 Silver</option>
                    <option value="999.9 Fine">999.9 Fine</option>
                </select>

            </div>

            <!-- Primary Modal Trigger for creating a new product record -->
            <div>
                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addItemModal" title="Open form to add a new inventory item">
                    &#43; Add New Item
                </button>
            </div>
        </div><!-- End Toolbar -->


        <!-- ---------------------------------------------------------------------- -->
        <!-- SUBSECTION 2B: DATE FILTER ROW                                         -->
        <!-- Filter inventory by item registration date range                       -->
        <!-- ---------------------------------------------------------------------- -->
        <div class="date-filter-row" aria-label="Date Range Filter">
            <span class="filter-label">Added Date Range:</span>
            <input type="date" id="inv-date-from" class="date-input" value="2026-06-01" aria-label="From added date" />
            <span style="color: var(--text-muted); font-size: 12px;">to</span>
            <input type="date" id="inv-date-to" class="date-input" value="2026-08-31" aria-label="To added date" />
            <button type="button" class="btn btn-secondary btn-sm" onclick="filterByDateRange()">Apply</button>
            <button type="button" class="btn btn-outline btn-sm" onclick="resetDateRange()">Reset</button>
        </div>


        <!-- ---------------------------------------------------------------------- -->
        <!-- SUBSECTION 2C: DATA TABLE                                              -->
        <!-- 10 Comprehensive inventory records with pricing and stock statuses     -->
        <!-- ---------------------------------------------------------------------- -->
        <div style="overflow-x: auto;">
            <table class="data-table" id="inventory-table" aria-label="SilverCore Inventory Stock Table">
                <thead>
                    <tr>
                        <th scope="col">Item ID</th>
                        <th scope="col">Category</th>
                        <th scope="col">Item Name</th>
                        <th scope="col">Weight</th>
                        <th scope="col">Purity</th>
                        <th scope="col" style="text-align: right;">Qty</th>
                        <th scope="col" style="text-align: right;">Price/Unit</th>
                        <th scope="col" style="text-align: right;">Total Value</th>
                        <th scope="col">Added Date</th>
                        <th scope="col" style="text-align: center;">Status</th>
                        <th scope="col" style="text-align: center;">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    
                    <!-- ITEM ROW 1: Bullion Bar 1kg -->
                    <tr data-cat="Bullion" data-purity="999 Fine" data-date="2026-06-10">
                        <td class="cell-primary">SLV-0041</td>
                        <td><span class="badge badge-purple">Bullion</span></td>
                        <td>
                            <div class="cell-primary">999 Fine Silver Bar 1kg</div>
                            <div class="cell-secondary">Cast Ingot &bull; Serialized</div>
                        </td>
                        <td>1000g</td>
                        <td><span class="badge badge-teal">999 Fine</span></td>
                        <td style="text-align: right; font-weight: 600;">284</td>
                        <td style="text-align: right;">&#8377;308</td>
                        <td class="cell-amount" style="text-align: right;">&#8377;87,472</td>
                        <td>2026-06-10</td>
                        <td style="text-align: center;"><span class="badge badge-success">In Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0041">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                    <!-- ITEM ROW 2: Bullion Bar 500g -->
                    <tr data-cat="Bullion" data-purity="999 Fine" data-date="2026-06-15">
                        <td class="cell-primary">SLV-0042</td>
                        <td><span class="badge badge-purple">Bullion</span></td>
                        <td>
                            <div class="cell-primary">999 Fine Silver Bar 500g</div>
                            <div class="cell-secondary">Cast Ingot &bull; Serialized</div>
                        </td>
                        <td>500g</td>
                        <td><span class="badge badge-teal">999 Fine</span></td>
                        <td style="text-align: right; font-weight: 600;">512</td>
                        <td style="text-align: right;">&#8377;154</td>
                        <td class="cell-amount" style="text-align: right;">&#8377;78,848</td>
                        <td>2026-06-15</td>
                        <td style="text-align: center;"><span class="badge badge-success">In Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0042">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                    <!-- ITEM ROW 3: Sterling Chain (Low Stock) -->
                    <tr data-cat="Jewelry" data-purity="925 Sterling" data-date="2026-07-02">
                        <td class="cell-primary">SLV-0043</td>
                        <td><span class="badge badge-info">Jewelry</span></td>
                        <td>
                            <div class="cell-primary">925 Sterling Chain &ndash; 18"</div>
                            <div class="cell-secondary">Rhodium Polish &bull; Curb Link</div>
                        </td>
                        <td>12g</td>
                        <td><span class="badge badge-info">925 Sterling</span></td>
                        <td style="text-align: right; font-weight: 600; color: var(--warning);">18</td>
                        <td style="text-align: right;">&#8377;132</td>
                        <td class="cell-amount" style="text-align: right;">&#8377;2,376</td>
                        <td>2026-07-02</td>
                        <td style="text-align: center;"><span class="badge badge-warning">Low Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0043">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                    <!-- ITEM ROW 4: Sterling Bracelet Set -->
                    <tr data-cat="Jewelry" data-purity="925 Sterling" data-date="2026-07-08">
                        <td class="cell-primary">SLV-0044</td>
                        <td><span class="badge badge-info">Jewelry</span></td>
                        <td>
                            <div class="cell-primary">925 Sterling Bracelet Set</div>
                            <div class="cell-secondary">Hand-engraved floral motifs</div>
                        </td>
                        <td>28g</td>
                        <td><span class="badge badge-info">925 Sterling</span></td>
                        <td style="text-align: right; font-weight: 600;">94</td>
                        <td style="text-align: right;">&#8377;196</td>
                        <td class="cell-amount" style="text-align: right;">&#8377;18,424</td>
                        <td>2026-07-08</td>
                        <td style="text-align: center;"><span class="badge badge-success">In Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0044">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                    <!-- ITEM ROW 5: Utensils Dinner Spoon Set (Low Stock) -->
                    <tr data-cat="Utensils" data-purity="800 Silver" data-date="2026-07-15">
                        <td class="cell-primary">SLV-0045</td>
                        <td><span class="badge badge-orange">Utensils</span></td>
                        <td>
                            <div class="cell-primary">Dinner Spoon Set (6pc)</div>
                            <div class="cell-secondary">Traditional dining silverware</div>
                        </td>
                        <td>180g</td>
                        <td><span class="badge badge-muted">800 Silver</span></td>
                        <td style="text-align: right; font-weight: 600; color: var(--warning);">7</td>
                        <td style="text-align: right;">&#8377;320</td>
                        <td class="cell-amount" style="text-align: right;">&#8377;2,240</td>
                        <td>2026-07-15</td>
                        <td style="text-align: center;"><span class="badge badge-warning">Low Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0045">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                    <!-- ITEM ROW 6: Silver Eagle Coin -->
                    <tr data-cat="Coins" data-purity="999 Fine" data-date="2026-07-20">
                        <td class="cell-primary">SLV-0046</td>
                        <td><span class="badge badge-teal">Coins</span></td>
                        <td>
                            <div class="cell-primary">1oz Silver Eagle Coin</div>
                            <div class="cell-secondary">Minted Bullion Coin</div>
                        </td>
                        <td>31.1g</td>
                        <td><span class="badge badge-teal">999 Fine</span></td>
                        <td style="text-align: right; font-weight: 600;">640</td>
                        <td style="text-align: right;">&#8377;39</td>
                        <td class="cell-amount" style="text-align: right;">&#8377;24,960</td>
                        <td>2026-07-20</td>
                        <td style="text-align: center;"><span class="badge badge-success">In Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0046">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                    <!-- ITEM ROW 7: Fine Silver Granules -->
                    <tr data-cat="Granules" data-purity="999.9 Fine" data-date="2026-07-25">
                        <td class="cell-primary">SLV-0047</td>
                        <td><span class="badge badge-purple">Granules</span></td>
                        <td>
                            <div class="cell-primary">Fine Silver Granules</div>
                            <div class="cell-secondary">Casting grain for jewelers</div>
                        </td>
                        <td>per kg</td>
                        <td><span class="badge badge-teal">999.9 Fine</span></td>
                        <td style="text-align: right; font-weight: 600;">38</td>
                        <td style="text-align: right;">&#8377;1,156</td>
                        <td class="cell-amount" style="text-align: right;">&#8377;43,928</td>
                        <td>2026-07-25</td>
                        <td style="text-align: center;"><span class="badge badge-success">In Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0047">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                    <!-- ITEM ROW 8: Tea Service Set (Out of Stock) -->
                    <tr data-cat="Utensils" data-purity="925 Sterling" data-date="2026-08-01">
                        <td class="cell-primary">SLV-0048</td>
                        <td><span class="badge badge-orange">Utensils</span></td>
                        <td>
                            <div class="cell-primary">Tea Service Set &ndash; 4pc</div>
                            <div class="cell-secondary">Teapot, milk jug, sugar pot &amp; tray</div>
                        </td>
                        <td>640g</td>
                        <td><span class="badge badge-info">925 Sterling</span></td>
                        <td style="text-align: right; font-weight: 600; color: var(--danger);">0</td>
                        <td style="text-align: right;">&#8377;5,800</td>
                        <td class="cell-amount muted" style="text-align: right;">&ndash;</td>
                        <td>2026-08-01</td>
                        <td style="text-align: center;"><span class="badge badge-danger">Out of Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0048">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                    <!-- ITEM ROW 9: Filigree Pendant -->
                    <tr data-cat="Jewelry" data-purity="925 Sterling" data-date="2026-08-05">
                        <td class="cell-primary">SLV-0049</td>
                        <td><span class="badge badge-info">Jewelry</span></td>
                        <td>
                            <div class="cell-primary">Filigree Pendant</div>
                            <div class="cell-secondary">Artisan wirework pendant</div>
                        </td>
                        <td>5g</td>
                        <td><span class="badge badge-info">925 Sterling</span></td>
                        <td style="text-align: right; font-weight: 600;">211</td>
                        <td style="text-align: right;">&#8377;70</td>
                        <td class="cell-amount" style="text-align: right;">&#8377;14,770</td>
                        <td>2026-08-05</td>
                        <td style="text-align: center;"><span class="badge badge-success">In Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0049">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                    <!-- ITEM ROW 10: 999 Fine Silver Round 1oz -->
                    <tr data-cat="Bullion" data-purity="999 Fine" data-date="2026-08-10">
                        <td class="cell-primary">SLV-0050</td>
                        <td><span class="badge badge-purple">Bullion</span></td>
                        <td>
                            <div class="cell-primary">999 Fine Silver Round 1oz</div>
                            <div class="cell-secondary">Commemorative medallion</div>
                        </td>
                        <td>31.1g</td>
                        <td><span class="badge badge-teal">999 Fine</span></td>
                        <td style="text-align: right; font-weight: 600;">1,200</td>
                        <td style="text-align: right;">&#8377;39</td>
                        <td class="cell-amount" style="text-align: right;">&#8377;46,800</td>
                        <td>2026-08-10</td>
                        <td style="text-align: center;"><span class="badge badge-success">In Stock</span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" data-bs-toggle="modal" data-bs-target="#editItemModal" title="Edit SLV-0050">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>

                </tbody>
            </table>
        </div><!-- End Overflow Wrap -->


        <!-- ---------------------------------------------------------------------- -->
        <!-- SUBSECTION 2D: TABLE FOOTER                                            -->
        <!-- Displays aggregate record count and pagination indicator               -->
        <!-- ---------------------------------------------------------------------- -->
        <div class="table-footer" id="inv-table-footer">
            Showing 10 of 10 items
        </div>

    </div><!-- End Data Table Wrap -->


    <!-- ========================================================================== -->
    <!-- SECTION 3: MODAL 1 - ADD NEW INVENTORY ITEM (#addItemModal)                -->
    <!-- Purpose: Capture standard catalog properties plus Indian bullion trade     -->
    <!--          workshop manufacturing metrics (Aapel, Tuch, Fine weight, Labour) -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="addItemModal" tabindex="-1" aria-labelledby="addItemModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                
                <!-- MODAL HEADER -->
                <div class="modal-header">
                    <h5 class="modal-title" id="addItemModalLabel">Add New Inventory Item</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close">&times;</button>
                </div>

                <!-- MODAL BODY -->
                <div class="modal-body">
                    
                    <!-- BASIC ITEM DETAILS -->
                    <!-- Item Name -->
                    <div class="form-group">
                        <label class="form-label" for="add-item-name">Item Name</label>
                        <input type="text" id="add-item-name" class="form-control" placeholder="e.g. 999 Fine Silver Bar 1kg" required />
                    </div>

                    <!-- Category & Purity Selection -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="add-item-cat">Category</label>
                            <select id="add-item-cat" class="form-control">
                                <option value="Bullion">Bullion</option>
                                <option value="Jewelry">Jewelry</option>
                                <option value="Utensils">Utensils</option>
                                <option value="Coins">Coins</option>
                                <option value="Granules">Granules</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="add-item-purity">Purity</label>
                            <select id="add-item-purity" class="form-control">
                                <option value="999 Fine">999 Fine</option>
                                <option value="925 Sterling">925 Sterling</option>
                                <option value="800 Silver">800 Silver</option>
                                <option value="999.9 Fine">999.9 Fine</option>
                            </select>
                        </div>
                    </div>

                    <!-- Weight & Inventory Status -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="add-item-weight">Weight (Unit / Specification)</label>
                            <input type="text" id="add-item-weight" class="form-control" placeholder="e.g. 1000g, 500g, 12g, 1oz" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="add-item-status">Stock Status</label>
                            <select id="add-item-status" class="form-control">
                                <option value="In Stock">In Stock</option>
                                <option value="Low Stock">Low Stock</option>
                                <option value="Out of Stock">Out of Stock</option>
                            </select>
                        </div>
                    </div>

                    <!-- Quantity & Price with Dynamic Valuation Calculator -->
                    <!-- Note: onchange calls calcInventoryTotal() defined in silvercore.js -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="inv-qty">Quantity</label>
                            <input type="number" id="inv-qty" class="form-control" min="0" value="1" oninput="calcInventoryTotal()" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="inv-price">Price Per Unit (&#8377;)</label>
                            <input type="number" id="inv-price" class="form-control" min="0" step="any" placeholder="Price in &#8377;" oninput="calcInventoryTotal()" />
                        </div>
                    </div>

                    <!-- Real-time Total Stock Value Preview -->
                    <div class="form-group">
                        <div id="inv-total-preview" class="total-preview" aria-live="polite">
                            Total Stock Value = 0 &times; &#8377;0 = &#8377;0
                        </div>
                    </div>

                    <!-- WORKSHOP DETAILS SUBSECTION -->
                    <!-- Educational Note: Specific to Indian bullion, refining, and casting workshops. -->
                    <!-- Tracks Aapel (raw metal given), Tuch (purity assay), Fine metal yielded, and Labour costs. -->
                    <div class="workshop-section">
                        <div class="workshop-label">Workshop Manufacturing &amp; Touch Details</div>
                        
                        <!-- Workshop Row 1: Date, Product Name, Aapel Weight -->
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="add-ws-date">Workshop Date</label>
                                <input type="date" id="add-ws-date" class="form-control" value="2026-10-16" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="add-ws-prod">Product Name</label>
                                <input type="text" id="add-ws-prod" class="form-control" placeholder="Workshop product" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="add-ws-aapel">Aapel Weight (g)</label>
                                <input type="number" id="add-ws-aapel" class="form-control" step="0.01" placeholder="Raw weight given" />
                            </div>
                        </div>

                        <!-- Workshop Row 2: Tuch Weight, Net Weight, Tuch % -->
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="add-ws-tuchwt">Tuch Weight (g)</label>
                                <input type="number" id="add-ws-tuchwt" class="form-control" step="0.01" placeholder="Assayed weight" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="add-ws-netwt">Net Weight (g)</label>
                                <input type="number" id="add-ws-netwt" class="form-control" step="0.01" placeholder="Finished piece weight" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="add-ws-tuch">Tuch (Purity %)</label>
                                <input type="number" id="add-ws-tuch" class="form-control" step="0.01" placeholder="e.g. 99.90 or 92.50" />
                            </div>
                        </div>

                        <!-- Workshop Row 3: Fine (g), Labour, Aavel Fine (g) -->
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="add-ws-fine">Fine (g)</label>
                                <input type="number" id="add-ws-fine" class="form-control" step="0.01" placeholder="Calculated fine metal" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="add-ws-labour">Labour (&#8377;)</label>
                                <input type="number" id="add-ws-labour" class="form-control" step="0.01" placeholder="Casting/making charge" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="add-ws-aavel-fine">Aavel Fine (g)</label>
                                <input type="number" id="add-ws-aavel-fine" class="form-control" step="0.01" placeholder="Received fine metal" />
                            </div>
                        </div>

                        <!-- Workshop Row 4: Aavel Labour, Rejection Weight & Touch -->
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="add-ws-aavel-labour">Aavel Labour (&#8377;)</label>
                                <input type="number" id="add-ws-aavel-labour" class="form-control" step="0.01" placeholder="Settled labour cost" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="add-ws-rejection">Rejection Weight &amp; Touch</label>
                                <input type="text" id="add-ws-rejection" class="form-control" placeholder="e.g. 0.50g / 92.5%" />
                            </div>
                        </div>

                    </div><!-- End Workshop Section -->

                </div><!-- End Modal Body -->

                <!-- MODAL FOOTER -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary" onclick="submitNewItem()">Add Item</button>
                </div>

            </div>
        </div>
    </div><!-- End Add Item Modal -->


    <!-- ========================================================================== -->
    <!-- SECTION 4: MODAL 2 - EDIT INVENTORY ITEM (#editItemModal)                  -->
    <!-- Purpose: Pre-filled with SLV-0041 data for updating prices, stock, or      -->
    <!--          workshop manufacturing assay records.                             -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="editItemModal" tabindex="-1" aria-labelledby="editItemModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                
                <!-- MODAL HEADER -->
                <div class="modal-header">
                    <h5 class="modal-title" id="editItemModalLabel">Edit Inventory Item &ndash; SLV-0041</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close">&times;</button>
                </div>

                <!-- MODAL BODY -->
                <div class="modal-body">
                    
                    <!-- Item Name -->
                    <div class="form-group">
                        <label class="form-label" for="edit-item-name">Item Name</label>
                        <input type="text" id="edit-item-name" class="form-control" value="999 Fine Silver Bar 1kg" required />
                    </div>

                    <!-- Category & Purity Selection -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="edit-item-cat">Category</label>
                            <select id="edit-item-cat" class="form-control">
                                <option value="Bullion" selected="selected">Bullion</option>
                                <option value="Jewelry">Jewelry</option>
                                <option value="Utensils">Utensils</option>
                                <option value="Coins">Coins</option>
                                <option value="Granules">Granules</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="edit-item-purity">Purity</label>
                            <select id="edit-item-purity" class="form-control">
                                <option value="999 Fine" selected="selected">999 Fine</option>
                                <option value="925 Sterling">925 Sterling</option>
                                <option value="800 Silver">800 Silver</option>
                                <option value="999.9 Fine">999.9 Fine</option>
                            </select>
                        </div>
                    </div>

                    <!-- Weight & Inventory Status -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="edit-item-weight">Weight (Unit / Specification)</label>
                            <input type="text" id="edit-item-weight" class="form-control" value="1000g" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="edit-item-status">Stock Status</label>
                            <select id="edit-item-status" class="form-control">
                                <option value="In Stock" selected="selected">In Stock</option>
                                <option value="Low Stock">Low Stock</option>
                                <option value="Out of Stock">Out of Stock</option>
                            </select>
                        </div>
                    </div>

                    <!-- Quantity & Price with Dynamic Valuation Calculator -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="edit-inv-qty">Quantity</label>
                            <input type="number" id="edit-inv-qty" class="form-control" min="0" value="284" oninput="calcEditInventoryTotal()" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="edit-inv-price">Price Per Unit (&#8377;)</label>
                            <input type="number" id="edit-inv-price" class="form-control" min="0" step="any" value="308" oninput="calcEditInventoryTotal()" />
                        </div>
                    </div>

                    <!-- Pre-calculated Total Stock Value Preview -->
                    <div class="form-group">
                        <div id="edit-inv-total-preview" class="total-preview" aria-live="polite">
                            Total Stock Value = 284 &times; &#8377;308 = <strong>&#8377;87,472</strong>
                        </div>
                    </div>

                    <!-- PRE-FILLED WORKSHOP DETAILS SUBSECTION -->
                    <div class="workshop-section">
                        <div class="workshop-label">Workshop Manufacturing &amp; Touch Details</div>
                        
                        <!-- Row 1 -->
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-date">Workshop Date</label>
                                <input type="date" id="edit-ws-date" class="form-control" value="2026-06-10" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-prod">Product Name</label>
                                <input type="text" id="edit-ws-prod" class="form-control" value="999 Fine Silver Bar 1kg" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-aapel">Aapel Weight (g)</label>
                                <input type="number" id="edit-ws-aapel" class="form-control" step="0.01" value="1020.50" />
                            </div>
                        </div>

                        <!-- Row 2 -->
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-tuchwt">Tuch Weight (g)</label>
                                <input type="number" id="edit-ws-tuchwt" class="form-control" step="0.01" value="1000.00" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-netwt">Net Weight (g)</label>
                                <input type="number" id="edit-ws-netwt" class="form-control" step="0.01" value="1000.00" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-tuch">Tuch (Purity %)</label>
                                <input type="number" id="edit-ws-tuch" class="form-control" step="0.01" value="99.90" />
                            </div>
                        </div>

                        <!-- Row 3 -->
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-fine">Fine (g)</label>
                                <input type="number" id="edit-ws-fine" class="form-control" step="0.01" value="999.00" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-labour">Labour (&#8377;)</label>
                                <input type="number" id="edit-ws-labour" class="form-control" step="0.01" value="450.00" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-aavel-fine">Aavel Fine (g)</label>
                                <input type="number" id="edit-ws-aavel-fine" class="form-control" step="0.01" value="999.00" />
                            </div>
                        </div>

                        <!-- Row 4 -->
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-aavel-labour">Aavel Labour (&#8377;)</label>
                                <input type="number" id="edit-ws-aavel-labour" class="form-control" step="0.01" value="450.00" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="edit-ws-rejection">Rejection Weight &amp; Touch</label>
                                <input type="text" id="edit-ws-rejection" class="form-control" value="0.00g / 0%" />
                            </div>
                        </div>

                    </div><!-- End Pre-filled Workshop Section -->

                </div><!-- End Modal Body -->

                <!-- MODAL FOOTER -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary" onclick="submitEditItem()">Update Item</button>
                </div>

            </div>
        </div>
    </div><!-- End Edit Item Modal -->


    <!-- ========================================================================== -->
    <!-- CLIENT-SIDE SCRIPTING: FILTERING & EDIT CALCULATIONS                       -->
    <!-- Purpose: Enhances user interactivity without full-page server round-trips  -->
    <!-- ========================================================================== -->
    <script>
        // Multi-criteria client-side filtering for Category & Purity dropdowns
        function applyDropdownFilters() {
            var catFilter = document.getElementById('inv-cat-filter').value;
            var purityFilter = document.getElementById('inv-purity-filter').value;
            var table = document.getElementById('inventory-table');
            var rows = table.querySelectorAll('tbody tr');
            var visibleCount = 0;

            rows.forEach(function (row) {
                var rowCat = row.getAttribute('data-cat') || '';
                var rowPurity = row.getAttribute('data-purity') || '';

                var matchCat = (catFilter === 'All' || rowCat.toLowerCase() === catFilter.toLowerCase());
                var matchPurity = (purityFilter === 'All' || rowPurity.toLowerCase() === purityFilter.toLowerCase());

                if (matchCat && matchPurity) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });

            // Update footer count indicator
            var footer = document.getElementById('inv-table-footer');
            if (footer) {
                footer.textContent = 'Showing ' + visibleCount + ' of 10 items';
            }
        }

        // Date range filtering
        function filterByDateRange() {
            var from = document.getElementById('inv-date-from').value;
            var to = document.getElementById('inv-date-to').value;
            var table = document.getElementById('inventory-table');
            var rows = table.querySelectorAll('tbody tr');
            var visibleCount = 0;

            rows.forEach(function (row) {
                var rowDate = row.getAttribute('data-date') || '';
                var show = true;
                if (from && rowDate < from) show = false;
                if (to && rowDate > to) show = false;

                if (show) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });

            var footer = document.getElementById('inv-table-footer');
            if (footer) {
                footer.textContent = 'Showing ' + visibleCount + ' of 10 items';
            }
        }

        // Reset Date Range
        function resetDateRange() {
            document.getElementById('inv-date-from').value = '2026-06-01';
            document.getElementById('inv-date-to').value = '2026-08-31';
            applyDropdownFilters();
        }

        // Dynamic Valuation calculation for Edit Modal
        function calcEditInventoryTotal() {
            var qty = parseFloat(document.getElementById('edit-inv-qty').value) || 0;
            var price = parseFloat(document.getElementById('edit-inv-price').value) || 0;
            var total = qty * price;
            var previewEl = document.getElementById('edit-inv-total-preview');
            if (previewEl) {
                previewEl.innerHTML = 'Total Stock Value = ' + qty + ' &times; &#8377;' + price.toLocaleString('en-IN') + ' = <strong>&#8377;' + total.toLocaleString('en-IN') + '</strong>';
            }
        }

        // Notification helpers for modal submissions
        function submitNewItem() {
            alert('Item added successfully to inventory.');
            var modalEl = document.getElementById('addItemModal');
            var modal = bootstrap.Modal.getInstance(modalEl);
            if (modal) modal.hide();
        }

        function submitEditItem() {
            alert('Inventory item SLV-0041 updated successfully.');
            var modalEl = document.getElementById('editItemModal');
            var modal = bootstrap.Modal.getInstance(modalEl);
            if (modal) modal.hide();
        }
    </script>

</asp:Content>
