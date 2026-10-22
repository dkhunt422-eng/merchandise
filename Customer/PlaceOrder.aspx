<%@ Page Title="Place an Order | SilverCore Customer Portal" Language="C#" MasterPageFile="~/Customer/CustomerMaster.Master" AutoEventWireup="true" CodeBehind="PlaceOrder.aspx.cs" Inherits="merchandise.Customer.PlaceOrder" %>

<%-- 
    ========================================================================
    SILVERCORE CLIENT COMMERCE PLATFORM - PLACE AN ORDER
    ========================================================================
    File: Customer/PlaceOrder.aspx
    Purpose: Primary wholesale procurement catalog and live order desk for registered
             jewelers and bullion houses. Enables interactive stock browsing, real-time
             shopping cart assembly, live spot price tracking, and order dispatch.
    Architecture:
      - Uses two primary view containers: #place-section (catalog & cart) and #success-section (order receipt).
      - Integrates with Scripts/silvercore.js for stateful cart calculations (addToCart, removeFromCart, placeOrder, placeAnother).
      - Provides dynamic client-side product filtering across categories (Bullion, Jewelry, Utensils, Coins, Granules).
    ========================================================================
--%>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <%-- Page-specific CSS enhancements for catalog toolbar and view switching --%>
    <style>
        .catalog-toolbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            margin-bottom: 20px;
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: var(--radius);
            padding: 14px 20px;
            box-shadow: var(--shadow-sm);
        }
        .catalog-controls {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .view-toggle-group {
            display: flex;
            align-items: center;
            border: 1.5px solid var(--border);
            border-radius: var(--radius-sm);
            overflow: hidden;
            background: #fff;
        }
        .view-toggle-btn {
            background: none;
            border: none;
            padding: 7px 10px;
            font-size: 13px;
            color: var(--text-secondary);
            cursor: pointer;
            transition: all var(--transition);
        }
        .view-toggle-btn.active {
            background: var(--primary-light);
            color: var(--primary);
        }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">
    
    <%-- ==================================================================== --%>
    <%-- SECTION 1: MAIN PROCUREMENT WORKSPACE (#place-section)               --%>
    <%-- Description: Visible by default. Contains the filterable product     --%>
    <%--              catalog, live sticky cart panel, and spot market ticker. --%>
    <%-- ==================================================================== --%>
    <!-- PLACE SECTION: Main interactive ordering desk housing the 9-item catalog and sticky shopping cart -->
    <div id="place-section">
        
        <!-- TOOLBAR: Real-time search, category dropdown filter, and layout toggles -->
        <div class="catalog-toolbar">
            <!-- Left: Search input field -->
            <div class="search-input-wrap" style="width: 320px;">
                <svg class="search-icon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                </svg>
                <input type="text" id="catalog-search" placeholder="Search bullion, jewelry, coins..." onkeyup="filterCatalog()" />
            </div>

            <!-- Right: Category Filter & Grid/List View Toggles -->
            <div class="catalog-controls">
                <!-- Category Filter Dropdown -->
                <select id="catalog-category-filter" class="form-control" style="width: 170px; font-size: 13px;" onchange="filterCatalog()">
                    <option value="all">All Categories</option>
                    <option value="Bullion">Bullion</option>
                    <option value="Jewelry">Jewelry</option>
                    <option value="Utensils">Utensils</option>
                    <option value="Coins">Coins</option>
                    <option value="Granules">Granules</option>
                </select>

                <!-- Grid / List View Toggle Group -->
                <div class="view-toggle-group">
                    <button type="button" class="view-toggle-btn active" id="btn-view-grid" onclick="setViewMode('grid')" title="Grid View">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/>
                            <rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/>
                        </svg>
                    </button>
                    <button type="button" class="view-toggle-btn" id="btn-view-list" onclick="setViewMode('list')" title="List View">
                        <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                            <line x1="8" y1="6" x2="21" y2="6"/><line x1="8" y1="12" x2="21" y2="12"/><line x1="8" y1="18" x2="21" y2="18"/>
                            <line x1="3" y1="6" x2="3.01" y2="6"/><line x1="3" y1="12" x2="3.01" y2="12"/><line x1="3" y1="18" x2="3.01" y2="18"/>
                        </svg>
                    </button>
                </div>
            </div>
        </div>

        <!-- CATALOG LAYOUT: 2-column split between the 3-column product grid and sticky cart panel -->
        <div class="catalog-layout">
            
            <!-- LEFT COLUMN: 9-Item Product Grid (id="product-grid") -->
            <div class="product-grid" id="product-grid">
                
                <!-- PRODUCT 1: SLV-0041 (999 Fine Silver Bar 1kg | 1000g &middot; 999 Fine | &#8377;308 | 284 avail) -->
                <div class="product-card" data-category="Bullion" data-name="999 Fine Silver Bar 1kg">
                    <div class="product-img">&#129352;</div>
                    <span class="product-category-badge">Bullion</span>
                    <div class="product-name">999 Fine Silver Bar 1kg</div>
                    <div class="product-spec">1000g &middot; 999 Fine</div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;308</span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail">284 avail.</span>
                    </div>
                    <button type="button" class="btn-add-order" onclick="addToCart('SLV-0041')">
                        + Add to Order
                    </button>
                </div>

                <!-- PRODUCT 2: SLV-0042 (999 Fine Silver Bar 500g | 500g &middot; 999 Fine | &#8377;154 | 512 avail) -->
                <div class="product-card" data-category="Bullion" data-name="999 Fine Silver Bar 500g">
                    <div class="product-img">&#129352;</div>
                    <span class="product-category-badge">Bullion</span>
                    <div class="product-name">999 Fine Silver Bar 500g</div>
                    <div class="product-spec">500g &middot; 999 Fine</div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;154</span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail">512 avail.</span>
                    </div>
                    <button type="button" class="btn-add-order" onclick="addToCart('SLV-0042')">
                        + Add to Order
                    </button>
                </div>

                <!-- PRODUCT 3: SLV-0043 (925 Sterling Chain&ndash;18" | 12g &middot; 925 Sterling | &#8377;132 | 18 avail | LOW STOCK) -->
                <div class="product-card" data-category="Jewelry" data-name="925 Sterling Chain 18">
                    <div class="product-img">&#128141;</div>
                    <span class="product-category-badge low-stock">Low Stock</span>
                    <div class="product-name">925 Sterling Chain&ndash;18"</div>
                    <div class="product-spec">12g &middot; 925 Sterling</div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;132</span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail font-bold" style="color: var(--warning);">18 avail.</span>
                    </div>
                    <button type="button" class="btn-add-order" onclick="addToCart('SLV-0043')">
                        + Add to Order
                    </button>
                </div>

                <!-- PRODUCT 4: SLV-0044 (925 Sterling Bracelet Set | 28g &middot; 925 Sterling | &#8377;196 | 94 avail) -->
                <div class="product-card" data-category="Jewelry" data-name="925 Sterling Bracelet Set">
                    <div class="product-img">&#128141;</div>
                    <span class="product-category-badge">Jewelry</span>
                    <div class="product-name">925 Sterling Bracelet Set</div>
                    <div class="product-spec">28g &middot; 925 Sterling</div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;196</span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail">94 avail.</span>
                    </div>
                    <button type="button" class="btn-add-order" onclick="addToCart('SLV-0044')">
                        + Add to Order
                    </button>
                </div>

                <!-- PRODUCT 5: SLV-0045 (Dinner Spoon Set 6pc | 180g &middot; 800 Silver | &#8377;320 | 7 avail | LOW STOCK) -->
                <div class="product-card" data-category="Utensils" data-name="Dinner Spoon Set 6pc">
                    <div class="product-img">&#127860;</div>
                    <span class="product-category-badge low-stock">Low Stock</span>
                    <div class="product-name">Dinner Spoon Set 6pc</div>
                    <div class="product-spec">180g &middot; 800 Silver</div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;320</span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail font-bold" style="color: var(--warning);">7 avail.</span>
                    </div>
                    <button type="button" class="btn-add-order" onclick="addToCart('SLV-0045')">
                        + Add to Order
                    </button>
                </div>

                <!-- PRODUCT 6: SLV-0046 (1oz Silver Eagle Coin | 31.1g &middot; 999 Fine | &#8377;39 | 640 avail) -->
                <div class="product-card" data-category="Coins" data-name="1oz Silver Eagle Coin">
                    <div class="product-img">&#129689;</div>
                    <span class="product-category-badge">Coins</span>
                    <div class="product-name">1oz Silver Eagle Coin</div>
                    <div class="product-spec">31.1g &middot; 999 Fine</div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;39</span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail">640 avail.</span>
                    </div>
                    <button type="button" class="btn-add-order" onclick="addToCart('SLV-0046')">
                        + Add to Order
                    </button>
                </div>

                <!-- PRODUCT 7: SLV-0047 (Fine Silver Granules | per kg &middot; 999.9 Fine | &#8377;1156 | 38 avail) -->
                <div class="product-card" data-category="Granules" data-name="Fine Silver Granules">
                    <div class="product-img">&#10024;</div>
                    <span class="product-category-badge">Granules</span>
                    <div class="product-name">Fine Silver Granules</div>
                    <div class="product-spec">per kg &middot; 999.9 Fine</div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;1,156</span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail">38 avail.</span>
                    </div>
                    <button type="button" class="btn-add-order" onclick="addToCart('SLV-0047')">
                        + Add to Order
                    </button>
                </div>

                <!-- PRODUCT 8: SLV-0049 (Filigree Pendant | 5g &middot; 925 Sterling | &#8377;70 | 211 avail) -->
                <div class="product-card" data-category="Jewelry" data-name="Filigree Pendant">
                    <div class="product-img">&#128141;</div>
                    <span class="product-category-badge">Jewelry</span>
                    <div class="product-name">Filigree Pendant</div>
                    <div class="product-spec">5g &middot; 925 Sterling</div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;70</span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail">211 avail.</span>
                    </div>
                    <button type="button" class="btn-add-order" onclick="addToCart('SLV-0049')">
                        + Add to Order
                    </button>
                </div>

                <!-- PRODUCT 9: SLV-0050 (999 Fine Silver Round 1oz | 31.1g &middot; 999 Fine | &#8377;39 | 1200 avail) -->
                <div class="product-card" data-category="Coins" data-name="999 Fine Silver Round 1oz">
                    <div class="product-img">&#129689;</div>
                    <span class="product-category-badge">Coins</span>
                    <div class="product-name">999 Fine Silver Round 1oz</div>
                    <div class="product-spec">31.1g &middot; 999 Fine</div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;39</span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail">1200 avail.</span>
                    </div>
                    <button type="button" class="btn-add-order" onclick="addToCart('SLV-0050')">
                        + Add to Order
                    </button>
                </div>

            </div>

            <!-- RIGHT COLUMN: Sticky Order Cart Panel -->
            <!-- ORDER CART: Displays line items, quantities, running totals, and MCX price marker -->
            <div>
                <div class="order-cart">
                    <h2 class="cart-title">Order Cart</h2>
                    
                    <!-- Empty State: Displayed when cart object has no items -->
                    <div class="cart-empty" id="cart-empty">
                        <div class="cart-empty-icon">&#128722;</div>
                        <div class="cart-empty-text">Your cart is empty.<br />Click "+ Add to Order" on any product to begin.</div>
                    </div>

                    <!-- Cart Body: Target container where silvercore.js renders active items -->
                    <div id="cart-body"></div>

                    <!-- Cart Footer: Contains total price and place order trigger (hidden initially) -->
                    <div id="cart-footer" style="display: none; flex-direction: column;">
                        <div class="cart-total">
                            <span>Subtotal:</span>
                            <span id="cart-total" class="cart-total-amount">&#8377;0</span>
                        </div>
                        <button type="button" class="btn-place-order" id="place-order-btn" onclick="placeOrder()">
                            Review &amp; Place Order
                        </button>
                    </div>
                </div>

                <!-- MCX LIVE COMMODITY TICKER: Real-time bullion benchmark -->
                <div class="mcx-side-ticker">
                    <div class="mcx-side-label">MCX SILVER SPOT BENCHMARK</div>
                    <div class="mcx-side-price">&#8377;91,420 <span style="font-size: 13px; font-weight: 500;">/kg</span></div>
                    <div class="mcx-side-change">&#9650; +0.84% (&#8377;760) &middot; Live Trading</div>
                </div>
            </div>

        </div>

    </div>

    <%-- ==================================================================== --%>
    <%-- SECTION 2: ORDER CONFIRMATION SCREEN (#success-section)              --%>
    <%-- Description: Hidden by default (display:none). Revealed dynamically  --%>
    <%--              when the client submits the order via placeOrder().     --%>
    <%-- ==================================================================== --%>
    <!-- SUCCESS SECTION: Displays confirmation checkmark, itemized summary, and reset action -->
    <div id="success-section" style="display: none;">
        <div class="success-page">
            <div class="success-card">
                
                <!-- Green Success Icon -->
                <div class="success-icon">&#10003;</div>
                
                <!-- Headline & Subtitle -->
                <h2 class="success-title">Order Placed Successfully!</h2>
                <p class="success-text">
                    Your wholesale silver procurement request has been submitted to the SilverCore bullion desk.
                    Our vault fulfillment team is processing your order and a formal proforma invoice will be delivered to your account shortly.
                </p>

                <!-- Dynamic Itemized Order Summary Box -->
                <div class="order-summary-box">
                    <div class="order-summary-label">ORDER BREAKDOWN &amp; ESTIMATE</div>
                    <div id="order-summary-lines">
                        <!-- Populated by silvercore.js placeOrder() -->
                    </div>
                </div>

                <!-- Return Button: Triggers placeAnother() in silvercore.js -->
                <button type="button" class="btn btn-primary" onclick="placeAnother()" style="padding: 10px 24px; font-size: 14px;">
                    Place Another Order
                </button>

            </div>
        </div>
    </div>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
    <%-- ==================================================================== --%>
    <%-- SECTION 3: CATALOG FILTERING & VIEW SCRIPTS                          --%>
    <%-- Description: Handles live text query matching and category filtering --%>
    <%-- ==================================================================== --%>
    <script>
        /**
         * filterCatalog:
         * Evaluates both the search query input and the category dropdown to update
         * visibility of product cards within the catalog grid.
         */
        function filterCatalog() {
            const query = (document.getElementById('catalog-search').value || '').toLowerCase().trim();
            const catFilter = document.getElementById('catalog-category-filter').value;
            const cards = document.querySelectorAll('.product-card');

            cards.forEach(function (card) {
                const name = (card.getAttribute('data-name') || '').toLowerCase();
                const category = card.getAttribute('data-category') || '';

                const matchesQuery = query === '' || name.indexOf(query) !== -1;
                const matchesCategory = catFilter === 'all' || category === catFilter;

                if (matchesQuery && matchesCategory) {
                    card.style.display = '';
                } else {
                    card.style.display = 'none';
                }
            });
        }

        /**
         * setViewMode:
         * Toggles the product grid display between standard 3-column card layout and 1-column list rows.
         */
        function setViewMode(mode) {
            const grid = document.getElementById('product-grid');
            const btnGrid = document.getElementById('btn-view-grid');
            const btnList = document.getElementById('btn-view-list');

            if (mode === 'list') {
                grid.style.gridTemplateColumns = '1fr';
                btnList.classList.add('active');
                btnGrid.classList.remove('active');
            } else {
                grid.style.gridTemplateColumns = 'repeat(3, 1fr)';
                btnGrid.classList.add('active');
                btnList.classList.remove('active');
            }
        }
    </script>
</asp:Content>
