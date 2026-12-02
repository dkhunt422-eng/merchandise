<%@ Page Title="Place an Order | SilverCore Customer Portal" Language="C#" MasterPageFile="~/Customer/CustomerMaster.Master" AutoEventWireup="true" CodeBehind="PlaceOrder.aspx.cs" Inherits="merchandise.Customer.PlaceOrder" %>
<%@ Import Namespace="merchandise.Data" %>

<asp:Content ID="HeadContentArea" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .catalog-toolbar {
            display: flex; align-items: center; justify-content: space-between; gap: 16px;
            margin-bottom: 20px; background: var(--bg-card); border: 1px solid var(--border);
            border-radius: var(--radius); padding: 14px 20px; box-shadow: var(--shadow-sm);
        }
        .catalog-controls { display: flex; align-items: center; gap: 12px; }
        .view-toggle-group { display: flex; align-items: center; border: 1.5px solid var(--border); border-radius: var(--radius-sm); overflow: hidden; background: #fff; }
        .view-toggle-btn { background: none; border: none; padding: 7px 10px; font-size: 13px; color: var(--text-secondary); cursor: pointer; transition: all var(--transition); }
        .view-toggle-btn.active { background: var(--primary-light); color: var(--primary); }
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 6px; font-weight: 500; text-align: center; }
    </style>
</asp:Content>

<asp:Content ID="MainContentArea" ContentPlaceHolderID="MainContent" runat="server">

    <% if (!string.IsNullOrEmpty(OrderErrorMessage)) { %>
    <div class="alert alert-danger" style="font-size: 13px; margin-bottom: 16px;">
        &#9888; <%= Server.HtmlEncode(OrderErrorMessage) %>
    </div>
    <% } %>

    <!-- SECTION 1: MAIN PROCUREMENT WORKSPACE (#place-section) -->
    <div id="place-section" style="display: <%= PlacedOrder == null ? "block" : "none" %>;">
        <div class="catalog-toolbar">
            <div class="search-input-wrap" style="width: 320px;">
                <svg class="search-icon" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/>
                </svg>
                <input type="text" id="catalog-search" placeholder="Search bullion, jewelry, coins..." onkeyup="filterCatalog()" />
            </div>

            <div class="catalog-controls">
                <select id="catalog-category-filter" class="form-control" style="width: 170px; font-size: 13px;" onchange="filterCatalog()">
                    <option value="all">All Categories</option>
                    <option value="Bullion">Bullion</option>
                    <option value="Jewelry">Jewelry</option>
                    <option value="Utensils">Utensils</option>
                    <option value="Coins">Coins</option>
                    <option value="Granules">Granules</option>
                </select>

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

        <div class="catalog-layout">
            <!-- LEFT COLUMN: Live Catalog from tbl_Inventory -->
            <div class="product-grid" id="product-grid">
                <% foreach (var p in ProductCatalog) { %>
                <div class="product-card" data-category="<%= Server.HtmlEncode(p.CategoryName) %>" data-name="<%= Server.HtmlEncode(p.ItemName) %>">
                    <div class="product-img"><%= GetCategoryIconEntity(p.CategoryName) %></div>
                    <span class="product-category-badge <%= p.StockStatus == "Low Stock" ? "low-stock" : "" %>">
                        <%= p.StockStatus == "Out of Stock" ? "Out of Stock" : (p.StockStatus == "Low Stock" ? "Low Stock" : Server.HtmlEncode(p.CategoryName)) %>
                    </span>
                    <div class="product-name"><%= Server.HtmlEncode(p.ItemName) %></div>
                    <div class="product-spec"><%= Server.HtmlEncode(p.WeightDisplay) %> &middot; <%= Server.HtmlEncode(p.Purity) %></div>
                    <div class="product-price-row">
                        <div>
                            <span class="product-price">&#8377;<%= SilverCoreRepository.FormatInr(p.PricePerUnit) %></span>
                            <span class="product-price-unit">/unit</span>
                        </div>
                        <span class="product-avail <%= p.StockQuantity <= 20 ? "font-bold" : "" %>" style="<%= p.StockQuantity == 0 ? "color:var(--danger);" : (p.StockQuantity <= 20 ? "color:var(--warning);" : "") %>"><%= p.StockQuantity %> avail.</span>
                    </div>
                    <% if (p.StockQuantity > 0) { %>
                    <button type="button" class="btn-add-order" onclick="addToCart('<%= Server.HtmlEncode(p.ItemSku) %>')">
                        + Add to Order
                    </button>
                    <% } else { %>
                    <button type="button" class="btn-add-order" disabled style="opacity:0.5;cursor:not-allowed;">
                        Out of Stock
                    </button>
                    <% } %>
                </div>
                <% } %>
            </div>

            <!-- RIGHT COLUMN: Sticky Order Cart Panel -->
            <div>
                <div class="order-cart">
                    <h2 class="cart-title">Order Cart</h2>
                    <asp:HiddenField ID="hfCartJson" runat="server" ClientIDMode="Static" />

                    <div class="cart-empty" id="cart-empty">
                        <div class="cart-empty-icon">&#128722;</div>
                        <div class="cart-empty-text">Your cart is empty.<br />Click "+ Add to Order" on any product to begin.</div>
                    </div>

                    <div id="cart-body"></div>

                    <div id="cart-footer" style="display: none; flex-direction: column;">
                        <div class="cart-total">
                            <span>Subtotal:</span>
                            <span id="cart-total" class="cart-total-amount">&#8377;0</span>
                        </div>
                        <asp:Button ID="btnConfirmPlaceOrder" runat="server"
                            Text="Review &amp; Place Order"
                            CssClass="btn-place-order"
                            ValidationGroup="OrderCartGroup"
                            CausesValidation="true"
                            OnClick="btnConfirmPlaceOrder_Click" />
                    </div>

                    <asp:CustomValidator ID="cvCart" runat="server"
                        ValidationGroup="OrderCartGroup"
                        ClientValidationFunction="validateCartClient"
                        OnServerValidate="ValidateCartNotEmpty"
                        ErrorMessage="Please add at least one item to your cart."
                        Text="&#9888; Please add at least one item to your cart."
                        CssClass="field-validator" Display="Dynamic" />
                </div>

                <!-- MCX LIVE COMMODITY TICKER -->
                <div class="mcx-side-ticker">
                    <div class="mcx-side-label">MCX SILVER SPOT BENCHMARK</div>
                    <div class="mcx-side-price">&#8377;<%= SilverRate != null ? SilverCoreRepository.FormatInr(SilverRate.CurrentRate) : "88,420" %> <span style="font-size: 13px; font-weight: 500;">/kg</span></div>
                    <div class="mcx-side-change"><%= (SilverRate == null || SilverRate.IsPositive) ? "&#9650; +" : "&#9660; " %><%= SilverRate != null ? SilverRate.ChangePercentage.ToString("0.00") : "1.40" %>% (&#8377;<%= SilverRate != null ? SilverCoreRepository.FormatInr(Math.Abs(SilverRate.ChangeAmount)) : "1,220" %>) &middot; Live Trading</div>
                </div>
            </div>
        </div>
    </div>

    <!-- SECTION 2: ORDER CONFIRMATION SCREEN (#success-section) -->
    <% if (PlacedOrder != null) { %>
    <div id="success-section">
        <div class="success-page">
            <div class="success-card">
                <div class="success-icon">&#10003;</div>
                <h2 class="success-title">Order <%= Server.HtmlEncode(PlacedOrder.OrderNumber) %> Placed Successfully!</h2>
                <p class="success-text">
                    Your wholesale silver procurement request has been committed to SilverCoreDB (Dispatch Slip: <strong><%= Server.HtmlEncode(PlacedOrder.DispatchSlip) %></strong>).
                    Vault inventory has been reserved and your order is now visible under My Orders.
                </p>

                <div class="order-summary-box">
                    <div class="order-summary-label">ORDER BREAKDOWN &amp; RECEIPT</div>
                    <div id="order-summary-lines">
                        <% foreach (var item in PlacedOrder.Items) { %>
                        <div class="summary-line">
                            <span><%= Server.HtmlEncode(item.ItemName) %> &times;<%= item.Quantity %></span>
                            <span>&#8377;<%= SilverCoreRepository.FormatInr(item.LineTotal) %></span>
                        </div>
                        <% } %>
                        <div class="summary-line total">
                            <span>Total</span>
                            <span>&#8377;<%= SilverCoreRepository.FormatInr(PlacedOrder.TotalAmount) %></span>
                        </div>
                    </div>
                </div>

                <div style="display:flex;gap:12px;justify-content:center;flex-wrap:wrap;">
                    <a href="<%: ResolveUrl("~/Customer/PlaceOrder.aspx") %>" class="btn btn-primary" style="padding: 10px 24px; font-size: 14px; text-decoration:none;">
                        Place Another Order
                    </a>
                    <a href="<%: ResolveUrl("~/Customer/MyOrders.aspx") %>" class="btn btn-secondary" style="padding: 10px 24px; font-size: 14px; text-decoration:none;">
                        View My Orders &rarr;
                    </a>
                </div>
            </div>
        </div>
    </div>
    <% } %>

</asp:Content>

<asp:Content ID="ScriptsContentArea" ContentPlaceHolderID="ScriptsContent" runat="server">
    <script>
        // Live catalog price & stock limits from SilverCoreDB
        window.CATALOG_ITEM_PRICES = <%= CatalogJson %>;

        // ASP.NET CustomValidator client callback
        function validateCartClient(source, args) {
            const val = document.getElementById('hfCartJson').value;
            try {
                const parsed = JSON.parse(val || '[]');
                args.IsValid = Array.isArray(parsed) && parsed.length > 0;
            } catch (e) {
                args.IsValid = false;
            }
        }

        function filterCatalog() {
            const query = (document.getElementById('catalog-search').value || '').toLowerCase().trim();
            const catFilter = document.getElementById('catalog-category-filter').value;
            const cards = document.querySelectorAll('.product-card');

            cards.forEach(function (card) {
                const name = (card.getAttribute('data-name') || '').toLowerCase();
                const category = card.getAttribute('data-category') || '';
                const matchesQuery = query === '' || name.indexOf(query) !== -1;
                const matchesCategory = catFilter === 'all' || category === catFilter;
                card.style.display = (matchesQuery && matchesCategory) ? '' : 'none';
            });
        }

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
