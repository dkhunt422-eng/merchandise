<%@ Page Title="Inventory Management | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Inventory.aspx.cs" Inherits="merchandise.Admin.Inventory" %>
<%@ Import Namespace="merchandise.Data" %>

<%-- 
================================================================================
 SILVERCORE JEWELRY MANAGEMENT SYSTEM
 PAGE: Admin/Inventory.aspx
 PURPOSE: Comprehensive Inventory, Stock Control, and Workshop Manufacturing Tracking.
          Backed by SilverCoreDB (tbl_Inventory + tbl_WorkshopDetails).
 VALIDATION STRATEGY:
          - 100% ASP.NET Server-Side Validation Controls ONLY (RequiredFieldValidator,
            RangeValidator, ValidationSummary, asp:Button with ValidationGroup).
          - Zero HTML5 'required' attributes. Zero custom JavaScript form validation.
================================================================================
--%>

<asp:Content ID="ContentHead" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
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
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="MainContent" ContentPlaceHolderID="MainContent" runat="server">

    <!-- ========================================================================== -->
    <!-- SECTION 1: INVENTORY KPI STATS ROW (4 CARDS)                               -->
    <!-- ========================================================================== -->
    <div class="stats-row" aria-label="Inventory Key Performance Indicators">
        <div class="stat-card blue">
            <div class="stat-icon" style="background: var(--primary-light); color: var(--primary);">&#128196;</div>
            <div class="stat-label">Total SKUs</div>
            <div class="stat-value blue"><%= TotalSkus %></div>
            <div class="stat-sub">Across <%= CategoryCount %> product categories</div>
        </div>

        <div class="stat-card green">
            <div class="stat-icon" style="background: var(--success-bg); color: var(--success);">&#9989;</div>
            <div class="stat-label">In Stock</div>
            <div class="stat-value green"><%= InStockCount %></div>
            <div class="stat-sub">Healthy warehouse reserves</div>
        </div>

        <div class="stat-card orange">
            <div class="stat-icon" style="background: var(--warning-bg); color: var(--warning);">&#9888;</div>
            <div class="stat-label">Low / Out</div>
            <div class="stat-value orange"><%= LowStockCount + OutOfStockCount %></div>
            <div class="stat-sub"><%= LowStockCount %> Low Stock &bull; <%= OutOfStockCount %> Out of Stock</div>
        </div>

        <div class="stat-card purple">
            <div class="stat-icon" style="background: var(--purple-bg); color: var(--purple);">&#8377;</div>
            <div class="stat-label">Total Value</div>
            <div class="stat-value purple">&#8377;<%= TotalValueCompact %></div>
            <div class="stat-sub">Estimated liquid market value</div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- SECTION 2: INVENTORY TABLE CONTAINER & CONTROLS                            -->
    <!-- ========================================================================== -->
    <div class="data-table-wrap">
        <div class="table-toolbar" role="search" aria-label="Inventory Table Filters">
            <div style="display: flex; align-items: center; gap: 12px; flex-wrap: wrap; flex: 1;">
                <div class="search-input-wrap" style="width: 250px;">
                    <span class="search-icon" aria-hidden="true">&#128269;</span>
                    <input type="text" id="inv-search" placeholder="Search SKU, name, purity..." aria-label="Search Inventory by SKU or name" />
                </div>

                <select id="inv-cat-filter" class="form-control" style="width: 160px;" onchange="applyDropdownFilters()" aria-label="Filter by Category">
                    <option value="All">All Categories</option>
                    <option value="Bullion">Bullion</option>
                    <option value="Jewelry">Jewelry</option>
                    <option value="Utensils">Utensils</option>
                    <option value="Coins">Coins</option>
                    <option value="Granules">Granules</option>
                </select>

                <select id="inv-purity-filter" class="form-control" style="width: 160px;" onchange="applyDropdownFilters()" aria-label="Filter by Purity">
                    <option value="All">All Purities</option>
                    <option value="999 Fine">999 Fine</option>
                    <option value="925 Sterling">925 Sterling</option>
                    <option value="800 Silver">800 Silver</option>
                    <option value="999.9 Fine">999.9 Fine</option>
                </select>
            </div>

            <div>
                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addItemModal" title="Open form to add a new inventory item">
                    &#43; Add New Item
                </button>
            </div>
        </div>

        <div class="date-filter-row" aria-label="Date Range Filter">
            <span class="filter-label">Added Date Range:</span>
            <input type="date" id="inv-date-from" class="date-input" value="2026-01-01" aria-label="From added date" />
            <span style="color: var(--text-muted); font-size: 12px;">to</span>
            <input type="date" id="inv-date-to" class="date-input" value="2026-12-31" aria-label="To added date" />
            <button type="button" class="btn btn-secondary btn-sm" onclick="filterByDateRange()">Apply</button>
            <button type="button" class="btn btn-outline btn-sm" onclick="resetDateRange()">Reset</button>
        </div>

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
                    <% foreach (var item in InventoryList) { %>
                    <tr data-cat="<%= Server.HtmlEncode(item.CategoryName) %>" data-purity="<%= Server.HtmlEncode(item.Purity) %>" data-date="<%= item.AddedDate.ToString("yyyy-MM-dd") %>">
                        <td class="cell-primary"><%= Server.HtmlEncode(item.ItemSku) %></td>
                        <td><span class="badge <%= GetCategoryBadgeClass(item.CategoryName) %>"><%= Server.HtmlEncode(item.CategoryName) %></span></td>
                        <td>
                            <div class="cell-primary"><%= Server.HtmlEncode(item.ItemName) %></div>
                            <div class="cell-secondary"><%= Server.HtmlEncode(item.WeightDisplay) %> &bull; <%= Server.HtmlEncode(item.Purity) %></div>
                        </td>
                        <td><%= Server.HtmlEncode(item.WeightDisplay) %></td>
                        <td><span class="badge <%= GetPurityBadgeClass(item.Purity) %>"><%= Server.HtmlEncode(item.Purity) %></span></td>
                        <td style="text-align: right; font-weight: 600; <%= item.StockQuantity == 0 ? "color: var(--danger);" : (item.StockQuantity <= 20 ? "color: var(--warning);" : "") %>"><%= item.StockQuantity.ToString("N0") %></td>
                        <td style="text-align: right;">&#8377;<%= SilverCoreRepository.FormatInr(item.PricePerUnit) %></td>
                        <td class="cell-amount <%= item.TotalValue == 0 ? "muted" : "" %>" style="text-align: right;"><%= item.TotalValue == 0 ? "&ndash;" : "&#8377;" + SilverCoreRepository.FormatInr(item.TotalValue) %></td>
                        <td><%= item.AddedDate.ToString("yyyy-MM-dd") %></td>
                        <td style="text-align: center;"><span class="badge <%= GetStockStatusBadgeClass(item.StockStatus) %>"><%= Server.HtmlEncode(item.StockStatus) %></span></td>
                        <td style="text-align: center;">
                            <button type="button" class="table-action-btn" onclick="openEditItemModal('<%= Server.HtmlEncode(item.ItemSku) %>')" title="Edit <%= Server.HtmlEncode(item.ItemSku) %>">
                                &#9998; Edit
                            </button>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>

        <div class="table-footer" id="inv-table-footer">
            Showing <%= InventoryList.Count %> of <%= InventoryList.Count %> items
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- SECTION 3: MODAL 1 - ADD NEW INVENTORY ITEM (#addItemModal)                -->
    <!-- 100% Pure ASP.NET Server Validation (ValidationGroup="AddItemGroup")       -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="addItemModal" tabindex="-1" aria-labelledby="addItemModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="addItemModalLabel">Add New Inventory Item</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:ValidationSummary ID="vsAddItem" runat="server"
                        ValidationGroup="AddItemGroup"
                        ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-group">
                        <label class="form-label" for="txtAddItemName">Item Name *</label>
                        <asp:TextBox ID="txtAddItemName" runat="server" CssClass="form-control" placeholder="e.g. 999 Fine Silver Bar 1kg" />
                        <asp:RequiredFieldValidator ID="rfvAddItemName" runat="server"
                            ControlToValidate="txtAddItemName" ValidationGroup="AddItemGroup"
                            ErrorMessage="Item Name is required." Text="&#9888; Item Name is required."
                            CssClass="field-validator" Display="Dynamic" />
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="ddlAddItemCat">Category</label>
                            <asp:DropDownList ID="ddlAddItemCat" runat="server" CssClass="form-control">
                                <asp:ListItem Value="Bullion">Bullion</asp:ListItem>
                                <asp:ListItem Value="Jewelry">Jewelry</asp:ListItem>
                                <asp:ListItem Value="Utensils">Utensils</asp:ListItem>
                                <asp:ListItem Value="Coins">Coins</asp:ListItem>
                                <asp:ListItem Value="Granules">Granules</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlAddItemPurity">Purity</label>
                            <asp:DropDownList ID="ddlAddItemPurity" runat="server" CssClass="form-control">
                                <asp:ListItem Value="999 Fine">999 Fine</asp:ListItem>
                                <asp:ListItem Value="925 Sterling">925 Sterling</asp:ListItem>
                                <asp:ListItem Value="800 Silver">800 Silver</asp:ListItem>
                                <asp:ListItem Value="999.9 Fine">999.9 Fine</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddItemWeight">Weight (Unit / Specification) *</label>
                            <asp:TextBox ID="txtAddItemWeight" runat="server" CssClass="form-control" placeholder="e.g. 1000g, 500g, 12g, 1oz" />
                            <asp:RequiredFieldValidator ID="rfvAddItemWeight" runat="server"
                                ControlToValidate="txtAddItemWeight" ValidationGroup="AddItemGroup"
                                ErrorMessage="Weight specification is required." Text="&#9888; Weight is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlAddItemStatus">Stock Status</label>
                            <asp:DropDownList ID="ddlAddItemStatus" runat="server" CssClass="form-control">
                                <asp:ListItem Value="In Stock">In Stock</asp:ListItem>
                                <asp:ListItem Value="Low Stock">Low Stock</asp:ListItem>
                                <asp:ListItem Value="Out of Stock">Out of Stock</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddItemQty">Quantity *</label>
                            <asp:TextBox ID="txtAddItemQty" runat="server" ClientIDMode="Static" CssClass="form-control" Text="1" oninput="calcInventoryTotal()" />
                            <asp:RequiredFieldValidator ID="rfvAddItemQty" runat="server"
                                ControlToValidate="txtAddItemQty" ValidationGroup="AddItemGroup"
                                ErrorMessage="Quantity is required." Text="&#9888; Quantity is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RangeValidator ID="rvAddItemQty" runat="server"
                                ControlToValidate="txtAddItemQty" ValidationGroup="AddItemGroup"
                                Type="Integer" MinimumValue="0" MaximumValue="1000000"
                                ErrorMessage="Quantity must be 0 or greater." Text="&#9888; Enter a valid whole number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddItemPrice">Price Per Unit (&#8377;) *</label>
                            <asp:TextBox ID="txtAddItemPrice" runat="server" ClientIDMode="Static" CssClass="form-control" placeholder="Price in INR" oninput="calcInventoryTotal()" />
                            <asp:RequiredFieldValidator ID="rfvAddItemPrice" runat="server"
                                ControlToValidate="txtAddItemPrice" ValidationGroup="AddItemGroup"
                                ErrorMessage="Price Per Unit is required." Text="&#9888; Price is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RangeValidator ID="rvAddItemPrice" runat="server"
                                ControlToValidate="txtAddItemPrice" ValidationGroup="AddItemGroup"
                                Type="Double" MinimumValue="1" MaximumValue="10000000"
                                ErrorMessage="Price must be greater than 0." Text="&#9888; Price must be greater than 0."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-group">
                        <div id="inv-total-preview" class="total-preview" aria-live="polite">
                            Total Stock Value = 0 &times; &#8377;0 = &#8377;0
                        </div>
                    </div>

                    <!-- WORKSHOP DETAILS SUBSECTION -->
                    <div class="workshop-section">
                        <div class="workshop-label">Workshop Manufacturing &amp; Touch Details</div>
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsDate">Workshop Date</label>
                                <asp:TextBox ID="txtAddWsDate" runat="server" TextMode="Date" CssClass="form-control" Text="2026-10-16" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsProd">Product Name</label>
                                <asp:TextBox ID="txtAddWsProd" runat="server" CssClass="form-control" placeholder="Workshop product" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsAapel">Aapel Weight (g)</label>
                                <asp:TextBox ID="txtAddWsAapel" runat="server" CssClass="form-control" placeholder="Raw weight given" />
                            </div>
                        </div>

                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsTuchWt">Tuch Weight (g)</label>
                                <asp:TextBox ID="txtAddWsTuchWt" runat="server" CssClass="form-control" placeholder="Assayed weight" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsNetWt">Net Weight (g)</label>
                                <asp:TextBox ID="txtAddWsNetWt" runat="server" CssClass="form-control" placeholder="Finished piece weight" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsTuch">Tuch (Purity %)</label>
                                <asp:TextBox ID="txtAddWsTuch" runat="server" CssClass="form-control" placeholder="e.g. 99.90 or 92.50" />
                            </div>
                        </div>

                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsFine">Fine (g)</label>
                                <asp:TextBox ID="txtAddWsFine" runat="server" CssClass="form-control" placeholder="Calculated fine metal" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsLabour">Labour (&#8377;)</label>
                                <asp:TextBox ID="txtAddWsLabour" runat="server" CssClass="form-control" placeholder="Casting/making charge" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsAavelFine">Aavel Fine (g)</label>
                                <asp:TextBox ID="txtAddWsAavelFine" runat="server" CssClass="form-control" placeholder="Received fine metal" />
                            </div>
                        </div>

                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsAavelLabour">Aavel Labour (&#8377;)</label>
                                <asp:TextBox ID="txtAddWsAavelLabour" runat="server" CssClass="form-control" placeholder="Settled labour cost" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddWsRejection">Rejection Weight &amp; Touch</label>
                                <asp:TextBox ID="txtAddWsRejection" runat="server" CssClass="form-control" placeholder="e.g. 0.50g / 92.5%" />
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnAddItem" runat="server"
                        Text="Add Item"
                        CssClass="btn btn-primary"
                        ValidationGroup="AddItemGroup"
                        CausesValidation="true"
                        OnClick="btnAddItem_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- SECTION 4: MODAL 2 - EDIT INVENTORY ITEM (#editItemModal)                  -->
    <!-- 100% Pure ASP.NET Server Validation (ValidationGroup="EditItemGroup")      -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="editItemModal" tabindex="-1" aria-labelledby="editItemModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="editItemModalLabel">Edit Inventory Item &ndash; <span id="edit-sku-badge">SLV-0041</span></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfEditItemSku" runat="server" ClientIDMode="Static" />

                    <asp:ValidationSummary ID="vsEditItem" runat="server"
                        ValidationGroup="EditItemGroup"
                        ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-group">
                        <label class="form-label" for="txtEditItemName">Item Name *</label>
                        <asp:TextBox ID="txtEditItemName" runat="server" ClientIDMode="Static" CssClass="form-control" />
                        <asp:RequiredFieldValidator ID="rfvEditItemName" runat="server"
                            ControlToValidate="txtEditItemName" ValidationGroup="EditItemGroup"
                            ErrorMessage="Item Name is required." Text="&#9888; Item Name is required."
                            CssClass="field-validator" Display="Dynamic" />
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="ddlEditItemCat">Category</label>
                            <asp:DropDownList ID="ddlEditItemCat" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="Bullion">Bullion</asp:ListItem>
                                <asp:ListItem Value="Jewelry">Jewelry</asp:ListItem>
                                <asp:ListItem Value="Utensils">Utensils</asp:ListItem>
                                <asp:ListItem Value="Coins">Coins</asp:ListItem>
                                <asp:ListItem Value="Granules">Granules</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlEditItemPurity">Purity</label>
                            <asp:DropDownList ID="ddlEditItemPurity" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="999 Fine">999 Fine</asp:ListItem>
                                <asp:ListItem Value="925 Sterling">925 Sterling</asp:ListItem>
                                <asp:ListItem Value="800 Silver">800 Silver</asp:ListItem>
                                <asp:ListItem Value="999.9 Fine">999.9 Fine</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditItemWeight">Weight (Unit / Specification) *</label>
                            <asp:TextBox ID="txtEditItemWeight" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditItemWeight" runat="server"
                                ControlToValidate="txtEditItemWeight" ValidationGroup="EditItemGroup"
                                ErrorMessage="Weight specification is required." Text="&#9888; Weight is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlEditItemStatus">Stock Status</label>
                            <asp:DropDownList ID="ddlEditItemStatus" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="In Stock">In Stock</asp:ListItem>
                                <asp:ListItem Value="Low Stock">Low Stock</asp:ListItem>
                                <asp:ListItem Value="Out of Stock">Out of Stock</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditItemQty">Quantity *</label>
                            <asp:TextBox ID="txtEditItemQty" runat="server" ClientIDMode="Static" CssClass="form-control" oninput="calcEditInventoryTotal()" />
                            <asp:RequiredFieldValidator ID="rfvEditItemQty" runat="server"
                                ControlToValidate="txtEditItemQty" ValidationGroup="EditItemGroup"
                                ErrorMessage="Quantity is required." Text="&#9888; Quantity is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RangeValidator ID="rvEditItemQty" runat="server"
                                ControlToValidate="txtEditItemQty" ValidationGroup="EditItemGroup"
                                Type="Integer" MinimumValue="0" MaximumValue="1000000"
                                ErrorMessage="Quantity must be 0 or greater." Text="&#9888; Enter a valid whole number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditItemPrice">Price Per Unit (&#8377;) *</label>
                            <asp:TextBox ID="txtEditItemPrice" runat="server" ClientIDMode="Static" CssClass="form-control" oninput="calcEditInventoryTotal()" />
                            <asp:RequiredFieldValidator ID="rfvEditItemPrice" runat="server"
                                ControlToValidate="txtEditItemPrice" ValidationGroup="EditItemGroup"
                                ErrorMessage="Price Per Unit is required." Text="&#9888; Price is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RangeValidator ID="rvEditItemPrice" runat="server"
                                ControlToValidate="txtEditItemPrice" ValidationGroup="EditItemGroup"
                                Type="Double" MinimumValue="1" MaximumValue="10000000"
                                ErrorMessage="Price must be greater than 0." Text="&#9888; Price must be greater than 0."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-group">
                        <div id="edit-inv-total-preview" class="total-preview" aria-live="polite">
                            Total Stock Value = 0 &times; &#8377;0 = <strong>&#8377;0</strong>
                        </div>
                    </div>

                    <div class="workshop-section">
                        <div class="workshop-label">Workshop Manufacturing &amp; Touch Details</div>
                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsDate">Workshop Date</label>
                                <asp:TextBox ID="txtEditWsDate" runat="server" ClientIDMode="Static" TextMode="Date" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsProd">Product Name</label>
                                <asp:TextBox ID="txtEditWsProd" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsAapel">Aapel Weight (g)</label>
                                <asp:TextBox ID="txtEditWsAapel" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                        </div>

                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsTuchWt">Tuch Weight (g)</label>
                                <asp:TextBox ID="txtEditWsTuchWt" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsNetWt">Net Weight (g)</label>
                                <asp:TextBox ID="txtEditWsNetWt" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsTuch">Tuch (Purity %)</label>
                                <asp:TextBox ID="txtEditWsTuch" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                        </div>

                        <div class="form-row form-row-3">
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsFine">Fine (g)</label>
                                <asp:TextBox ID="txtEditWsFine" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsLabour">Labour (&#8377;)</label>
                                <asp:TextBox ID="txtEditWsLabour" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsAavelFine">Aavel Fine (g)</label>
                                <asp:TextBox ID="txtEditWsAavelFine" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                        </div>

                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsAavelLabour">Aavel Labour (&#8377;)</label>
                                <asp:TextBox ID="txtEditWsAavelLabour" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditWsRejection">Rejection Weight &amp; Touch</label>
                                <asp:TextBox ID="txtEditWsRejection" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnUpdateItem" runat="server"
                        Text="Update Item"
                        CssClass="btn btn-primary"
                        ValidationGroup="EditItemGroup"
                        CausesValidation="true"
                        OnClick="btnUpdateItem_Click" />
                </div>
            </div>
        </div>
    </div>

    <script>
        const INVENTORY_DATA = <%= InventoryJson %>;
        const TOTAL_ITEMS_COUNT = <%= InventoryList.Count %>;

        function openEditItemModal(sku) {
            const d = INVENTORY_DATA[sku];
            if (!d) return;

            document.getElementById('hfEditItemSku').value = d.sku;
            document.getElementById('edit-sku-badge').textContent = d.sku;
            document.getElementById('txtEditItemName').value = d.name;
            document.getElementById('ddlEditItemCat').value = d.category;
            document.getElementById('ddlEditItemPurity').value = d.purity;
            document.getElementById('txtEditItemWeight').value = d.weight;
            document.getElementById('ddlEditItemStatus').value = d.status;
            document.getElementById('txtEditItemQty').value = d.qty;
            document.getElementById('txtEditItemPrice').value = d.price;

            document.getElementById('txtEditWsDate').value = d.wsDate || '';
            document.getElementById('txtEditWsProd').value = d.wsProd || '';
            document.getElementById('txtEditWsAapel').value = d.wsAapel || '';
            document.getElementById('txtEditWsTuchWt').value = d.wsTuchWt || '';
            document.getElementById('txtEditWsNetWt').value = d.wsNetWt || '';
            document.getElementById('txtEditWsTuch').value = d.wsTuch || '';
            document.getElementById('txtEditWsFine').value = d.wsFine || '';
            document.getElementById('txtEditWsLabour').value = d.wsLabour || '';
            document.getElementById('txtEditWsAavelFine').value = d.wsAavelFine || '';
            document.getElementById('txtEditWsAavelLabour').value = d.wsAavelLabour || '';
            document.getElementById('txtEditWsRejection').value = d.wsRejection || '';

            calcEditInventoryTotal();

            const modal = bootstrap.Modal.getOrCreateInstance(document.getElementById('editItemModal'));
            modal.show();
        }

        function applyDropdownFilters() {
            var catFilter = document.getElementById('inv-cat-filter').value;
            var purityFilter = document.getElementById('inv-purity-filter').value;
            var rows = document.querySelectorAll('#inventory-table tbody tr');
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

            var footer = document.getElementById('inv-table-footer');
            if (footer) footer.textContent = 'Showing ' + visibleCount + ' of ' + TOTAL_ITEMS_COUNT + ' items';
        }

        function filterByDateRange() {
            var from = document.getElementById('inv-date-from').value;
            var to = document.getElementById('inv-date-to').value;
            var rows = document.querySelectorAll('#inventory-table tbody tr');
            var visibleCount = 0;

            rows.forEach(function (row) {
                var rowDate = row.getAttribute('data-date') || '';
                var show = true;
                if (from && rowDate < from) show = false;
                if (to && rowDate > to) show = false;
                if (show) { row.style.display = ''; visibleCount++; }
                else { row.style.display = 'none'; }
            });

            var footer = document.getElementById('inv-table-footer');
            if (footer) footer.textContent = 'Showing ' + visibleCount + ' of ' + TOTAL_ITEMS_COUNT + ' items';
        }

        function resetDateRange() {
            document.getElementById('inv-date-from').value = '2026-01-01';
            document.getElementById('inv-date-to').value = '2026-12-31';
            document.getElementById('inv-cat-filter').value = 'All';
            document.getElementById('inv-purity-filter').value = 'All';
            document.getElementById('inv-search').value = '';
            applyDropdownFilters();
        }

        function calcEditInventoryTotal() {
            var qty = parseFloat(document.getElementById('txtEditItemQty').value) || 0;
            var price = parseFloat(document.getElementById('txtEditItemPrice').value) || 0;
            var total = qty * price;
            var previewEl = document.getElementById('edit-inv-total-preview');
            if (previewEl) {
                previewEl.innerHTML = 'Total Stock Value = ' + qty + ' &times; &#8377;' + price.toLocaleString('en-IN') + ' = <strong>&#8377;' + total.toLocaleString('en-IN') + '</strong>';
            }
        }
    </script>

</asp:Content>
