<%@ Page Title="Supplier Management | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Suppliers.aspx.cs" Inherits="merchandise.Admin.Suppliers" %>

<%--
    VALIDATION STRATEGY &mdash; Suppliers.aspx
    All form validation uses ASP.NET server-side controls ONLY.
    Validators: RequiredFieldValidator, RegularExpressionValidator, RangeValidator, ValidationSummary
    ValidationGroup="AddSupGroup" scopes to the Add Supplier modal.
--%>

<%-- HeadContent: Page-specific CSS including ASP.NET validator error styles --%>
<asp:Content ID="HeadContentSup" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        /* .field-validator: Inline red error text displayed below each invalid asp:TextBox */
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        /* .validation-summary-errors: Yellow summary box at top of modal listing all errors */
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="ContentSuppliers" ContentPlaceHolderID="MainContent" runat="server">
    <!-- ========================================================================== -->
    <!-- SECTION: KPI SUMMARY METRIC CARDS                                         -->
    <!-- Purpose: Display four key metrics summarizing supplier relationships,       -->
    <!--          active procurement pipelines, incoming freight, and assay purity. -->
    <!-- Educational Note: In precious metals trading, tracking supplier purity     -->
    <!--                   benchmarks and upcoming delivery dates is critical for   -->
    <!--                   hedging market exposure and production planning.         -->
    <!-- ========================================================================== -->
    <div class="stats-row">
        <!-- KPI Card 1: Total Suppliers (Blue) -->
        <div class="stat-card blue">
            <div class="stat-icon"><svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align: -2px; margin-right: 6px;"><rect x="4" y="2" width="16" height="20" rx="2" ry="2"/><line x1="9" y1="22" x2="9" y2="22"/><line x1="15" y1="22" x2="15" y2="22"/><line x1="9" y1="6" x2="9" y2="6"/><line x1="15" y1="6" x2="15" y2="6"/><line x1="9" y1="10" x2="9" y2="10"/><line x1="15" y1="10" x2="15" y2="10"/><line x1="9" y1="14" x2="9" y2="14"/><line x1="15" y1="14" x2="15" y2="14"/><line x1="9" y1="18" x2="9" y2="18"/><line x1="15" y1="18" x2="15" y2="18"/></svg></div>
            <div class="stat-label">TOTAL SUPPLIERS</div>
            <div class="stat-value blue">5</div>
            <div class="stat-sub">Domestic &amp; international smelters</div>
        </div>

        <!-- KPI Card 2: Active Suppliers (Green) -->
        <div class="stat-card green">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg></div>
            <div class="stat-label">ACTIVE</div>
            <div class="stat-value green">4</div>
            <div class="stat-sub">Approved assay vendor contracts</div>
        </div>

        <!-- KPI Card 3: Upcoming Deliveries (Purple) -->
        <div class="stat-card purple">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="1" y="3" width="15" height="13"/><polygon points="16 8 20 8 23 11 23 16 16 16 16 8"/><circle cx="5.5" cy="18.5" r="2.5"/><circle cx="18.5" cy="18.5" r="2.5"/></svg></div>
            <div class="stat-label">UPCOMING DELIVERIES</div>
            <div class="stat-value purple">4</div>
            <div class="stat-sub">Bullion shipments due this cycle</div>
        </div>

        <!-- KPI Card 4: Average Assayed Purity (Orange) -->
        <div class="stat-card orange">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/></svg></div>
            <div class="stat-label">AVG. PURITY</div>
            <div class="stat-value orange">99.88%</div>
            <div class="stat-sub">Quality benchmark: &gt;99.50%</div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- SECTION: SUPPLIERS DATA TABLE & SEARCH CONTROLS                           -->
    <!-- Purpose: Houses the suppliers search filter, date range filter, and        -->
    <!--          primary supplier information table with rating and status badges.  -->
    <!-- ========================================================================== -->
    <div class="data-table-wrap">
        <!-- Table Toolbar: Real-time search and Add Supplier modal trigger -->
        <div class="table-toolbar">
            <!-- Search Input: Filter table rows dynamically via silvercore.js (id="sup-search") -->
            <div class="search-input-wrap" style="width: 320px;">
                <span class="search-icon"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg></span>
                <input type="text" id="sup-search" placeholder="Search supplier, location, terms, status..." />
            </div>

            <!-- Toolbar Action: Add Supplier modal button -->
            <div style="display: flex; gap: 10px; align-items: center;">
                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addSupplierModal">
                    <span style="font-size: 16px; line-height: 1;">+</span> Add Supplier
                </button>
            </div>
        </div>

        <!-- Date Filter Row: Filter delivery schedules and shipment history -->
        <div class="date-filter-row">
            <span class="filter-label">Shipment Window:</span>
            <input type="date" class="form-control" style="width: 160px;" value="2026-06-01" />
            <span class="filter-label" style="font-weight: 400; text-transform: lowercase;">to</span>
            <input type="date" class="form-control" style="width: 160px;" value="2026-09-30" />
            <button type="button" class="btn btn-secondary btn-sm">Filter</button>
            <button type="button" class="btn btn-icon btn-sm" title="Reset date filters">&#8634; Reset</button>
        </div>

        <!-- Suppliers Ledger Table: Matches filterTable('sup-search', 'suppliers-table') in silvercore.js -->
        <table class="data-table" id="suppliers-table">
            <thead>
                <tr>
                    <th>SUPPLIER</th>
                    <th>LOCATION</th>
                    <th>AVG. PURITY</th>
                    <th>SHIPMENTS</th>
                    <th>LAST SHIPMENT</th>
                    <th>NEXT DELIVERY</th>
                    <th>TERMS</th>
                    <th>RATING</th>
                    <th>STATUS</th>
                    <th style="text-align: right;">ACTION</th>
                </tr>
            </thead>
            <tbody>
                <!-- Supplier 1: Hindustan Silver Refinery (SUP-01) -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init blue">H</div>
                            <div>
                                <div class="cell-primary">Hindustan Silver Refinery</div>
                                <div class="cell-secondary">SUP-01</div>
                            </div>
                        </div>
                    </td>
                    <td>Mumbai, MH</td>
                    <td><strong>99.91%</strong></td>
                    <td>18</td>
                    <td>2026-07-31</td>
                    <td>2026-08-14</td>
                    <td><span class="term-badge">Net 30</span></td>
                    <td>
                        <span class="stars">&#9733;&#9733;&#9733;&#9733;&#9733;</span>
                        <span style="font-size: 12px; font-weight: 600; margin-left: 3px; color: var(--text-primary);">4.8</span>
                    </td>
                    <td><span class="badge badge-success">Active</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editSupplierModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Supplier 2: Jaipur Metal Works (SUP-02) -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init orange">J</div>
                            <div>
                                <div class="cell-primary">Jaipur Metal Works</div>
                                <div class="cell-secondary">SUP-02</div>
                            </div>
                        </div>
                    </td>
                    <td>Jaipur, RJ</td>
                    <td><strong>99.84%</strong></td>
                    <td>11</td>
                    <td>2026-07-22</td>
                    <td>2026-08-20</td>
                    <td><span class="term-badge">Net 45</span></td>
                    <td>
                        <span class="stars">&#9733;&#9733;&#9733;&#9733;<span class="star-empty">&#9733;</span></span>
                        <span style="font-size: 12px; font-weight: 600; margin-left: 3px; color: var(--text-primary);">4.5</span>
                    </td>
                    <td><span class="badge badge-success">Active</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editSupplierModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Supplier 3: GlobalSilver Imports B.V. (SUP-03) -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init purple">G</div>
                            <div>
                                <div class="cell-primary">GlobalSilver Imports B.V.</div>
                                <div class="cell-secondary">SUP-03</div>
                            </div>
                        </div>
                    </td>
                    <td>Amsterdam, NL</td>
                    <td><strong>99.97%</strong></td>
                    <td>6</td>
                    <td>2026-07-15</td>
                    <td>2026-09-01</td>
                    <td><span class="term-badge">Net 60</span></td>
                    <td>
                        <span class="stars">&#9733;&#9733;&#9733;&#9733;&#9733;</span>
                        <span style="font-size: 12px; font-weight: 600; margin-left: 3px; color: var(--text-primary);">4.9</span>
                    </td>
                    <td><span class="badge badge-success">Active</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editSupplierModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Supplier 4: Ahmedabad Smelters Ltd. (SUP-04) -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init red">A</div>
                            <div>
                                <div class="cell-primary">Ahmedabad Smelters Ltd.</div>
                                <div class="cell-secondary">SUP-04</div>
                            </div>
                        </div>
                    </td>
                    <td>Ahmedabad, GJ</td>
                    <td><strong>99.71%</strong></td>
                    <td>4</td>
                    <td>2026-06-30</td>
                    <td><span class="text-muted">&mdash;</span></td>
                    <td><span class="term-badge" style="background: var(--warning-bg); color: var(--warning-text);">Advance</span></td>
                    <td>
                        <span class="stars">&#9733;&#9733;&#9733;<span class="star-empty">&#9733;&#9733;</span></span>
                        <span style="font-size: 12px; font-weight: 600; margin-left: 3px; color: var(--text-primary);">3.9</span>
                    </td>
                    <td><span class="badge badge-muted">Inactive</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editSupplierModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Supplier 5: Perth Mint Distribution (SUP-05) -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init teal">P</div>
                            <div>
                                <div class="cell-primary">Perth Mint Distribution</div>
                                <div class="cell-secondary">SUP-05</div>
                            </div>
                        </div>
                    </td>
                    <td>Perth, WA</td>
                    <td><strong>99.99%</strong></td>
                    <td>9</td>
                    <td>2026-07-28</td>
                    <td>2026-08-25</td>
                    <td><span class="term-badge">Net 30</span></td>
                    <td>
                        <span class="stars">&#9733;&#9733;&#9733;&#9733;&#9733;</span>
                        <span style="font-size: 12px; font-weight: 600; margin-left: 3px; color: var(--text-primary);">5.0</span>
                    </td>
                    <td><span class="badge badge-success">Active</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editSupplierModal">
                            Edit
                        </button>
                    </td>
                </tr>
            </tbody>
        </table>

        <!-- Table Footer -->
        <div class="table-footer">
            Showing 5 suppliers
        </div>
    </div>

    <!-- MODAL 1: ADD SUPPLIER MODAL                                                -->
    <!-- Trigger: "+ Add Supplier" button in table toolbar                          -->
    <!-- Purpose: Enrolls a new bullion refinery, smelter, or international mint     -->
    <!--          into SilverCore's accredited vendor directory.                     -->
    <%--
        VALIDATION STRATEGY &mdash; Add Supplier Modal:
        All validation uses .NET server controls only. No HTML5 required attributes.
        ValidationGroup="AddSupGroup" scopes validators exclusively to this modal.
    --%>
    <!-- ========================================================================== -->
    <div class="modal fade" id="addSupplierModal" tabindex="-1" aria-labelledby="addSupplierModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <!-- Modal Header -->
                <div class="modal-header">
                    <h5 class="modal-title" id="addSupplierModalLabel">Add New Bullion Supplier</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <!-- Modal Body: Supplier parameters and workshop integration -->
                <div class="modal-body">

                    <%--
                        VALIDATION SUMMARY: Collects all "AddSupGroup" errors in one box.
                        Appears at top of modal when validators fail.
                    --%>
                    <asp:ValidationSummary ID="vsAddSup" runat="server"
                        ValidationGroup="AddSupGroup"
                        ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <!-- Row 1: Supplier Name & Location -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierName">Supplier Name *</label>
                            <%-- asp:TextBox replaces <input type="text"> for server-side validation --%>
                            <asp:TextBox ID="txtAddSupplierName" runat="server"
                                CssClass="form-control"
                                placeholder="e.g. Royal Canadian Mint Dist." />
                            <%-- RequiredFieldValidator: Name must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddSupName" runat="server"
                                ControlToValidate="txtAddSupplierName"
                                ValidationGroup="AddSupGroup"
                                ErrorMessage="Supplier Name is required."
                                Text="&#9888; Supplier Name is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierLocation">Location (City, Country / State) *</label>
                            <asp:TextBox ID="txtAddSupplierLocation" runat="server"
                                CssClass="form-control"
                                placeholder="e.g. Ottawa, ON" />
                            <%-- RequiredFieldValidator: Location must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddSupLocation" runat="server"
                                ControlToValidate="txtAddSupplierLocation"
                                ValidationGroup="AddSupGroup"
                                ErrorMessage="Location is required."
                                Text="&#9888; Location is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <!-- Row 2: Contact Person & Phone -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierContact">Contact Person *</label>
                            <asp:TextBox ID="txtAddSupplierContact" runat="server"
                                CssClass="form-control"
                                placeholder="e.g. David Vance" />
                            <asp:RequiredFieldValidator ID="rfvAddSupContact" runat="server"
                                ControlToValidate="txtAddSupplierContact"
                                ValidationGroup="AddSupGroup"
                                ErrorMessage="Contact Person is required."
                                Text="&#9888; Contact Person is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierPhone">Contact Phone *</label>
                            <%-- Phone: asp:TextBox for server-side validation --%>
                            <asp:TextBox ID="txtAddSupplierPhone" runat="server"
                                CssClass="form-control"
                                placeholder="+1 613-555-0199" />
                            <asp:RequiredFieldValidator ID="rfvAddSupPhone" runat="server"
                                ControlToValidate="txtAddSupplierPhone"
                                ValidationGroup="AddSupGroup"
                                ErrorMessage="Phone number is required."
                                Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <%--
                                RegularExpressionValidator: validates phone number format.
                                Pattern allows international format with +, digits, spaces, dashes.
                            --%>
                            <asp:RegularExpressionValidator ID="revAddSupPhone" runat="server"
                                ControlToValidate="txtAddSupplierPhone"
                                ValidationGroup="AddSupGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,25}$"
                                ErrorMessage="Enter a valid phone number."
                                Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <!-- Row 3: Payment Terms, Average Purity & Next Delivery -->
                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="ddlAddSupTerms">Payment Terms *</label>
                            <select id="ddlAddSupTerms" class="form-control">
                                <option value="Net 30">Net 30</option>
                                <option value="Net 45">Net 45</option>
                                <option value="Net 60">Net 60</option>
                                <option value="Advance">Advance</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupplierPurity">Avg. Assay Purity (%) *</label>
                            <%-- Purity: asp:TextBox with RangeValidator for 90.00 to 100.00 --%>
                            <asp:TextBox ID="txtAddSupplierPurity" runat="server"
                                CssClass="form-control" Text="99.90" />
                            <asp:RequiredFieldValidator ID="rfvAddSupPurity" runat="server"
                                ControlToValidate="txtAddSupplierPurity"
                                ValidationGroup="AddSupGroup"
                                ErrorMessage="Assay Purity is required."
                                Text="&#9888; Purity is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <%--
                                RangeValidator: ensures purity is a decimal between 90.00 and 100.00.
                                Type="Double" handles decimal values correctly.
                            --%>
                            <asp:RangeValidator ID="rvAddSupPurity" runat="server"
                                ControlToValidate="txtAddSupplierPurity"
                                ValidationGroup="AddSupGroup"
                                Type="Double"
                                MinimumValue="90"
                                MaximumValue="100"
                                ErrorMessage="Purity must be between 90.00 and 100.00."
                                Text="&#9888; Purity must be 90&ndash;100."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupNextDelivery">Next Delivery Date (Optional)</label>
                            <input type="date" id="txtAddSupNextDelivery" class="form-control" />
                        </div>
                    </div>

                    <!-- Row 4: Operational Status -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="ddlAddSupStatus">Vendor Status *</label>
                            <select id="ddlAddSupStatus" class="form-control">
                                <option value="Active" selected="selected">Active</option>
                                <option value="Inactive">Inactive</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddSupRating">Quality Rating (1.0 to 5.0)</label>
                            <input type="number" id="txtAddSupRating" class="form-control" placeholder="5.0" step="0.1" min="1.0" max="5.0" value="4.8" />
                        </div>
                    </div>

                    <!-- Workshop Details Section -->
                    <div class="workshop-section">
                        <div class="workshop-label">REFINERY &amp; WORKSHOP DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtAddSupFacility">Refinery Facility / Smelter Unit</label>
                                <input type="text" id="txtAddSupFacility" class="form-control" placeholder="e.g. Unit 4 Electrolytic Smelting Hall" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddSupInspector">Assay Inspector / QA Officer</label>
                                <input type="text" id="txtAddSupInspector" class="form-control" placeholder="e.g. Dr. H. C. Joshi" />
                            </div>
                        </div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtAddSupCapacity">Monthly Ingot Allocation Capacity (kg)</label>
                                <input type="number" id="txtAddSupCapacity" class="form-control" placeholder="1000" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddSupNotes">Refinery Notes &amp; Hallmark Standards</label>
                                <input type="text" id="txtAddSupNotes" class="form-control" placeholder="e.g. LBMA accredited bars with bar serial certificates" />
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Modal Footer -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <%--
                        asp:Button: ValidationGroup="AddSupGroup" triggers all validators in that group.
                        ASP.NET runs client-side validation first (keeping modal open if invalid),
                        then server-side validation in btnAddSupplier_Click.
                    --%>
                    <asp:Button ID="btnAddSupplier" runat="server"
                        Text="Add Supplier"
                        CssClass="btn btn-primary"
                        ValidationGroup="AddSupGroup"
                        CausesValidation="true"
                        OnClick="btnAddSupplier_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 2: EDIT SUPPLIER MODAL                                               -->
    <!-- Trigger: "Edit" button on any supplier row                                 -->
    <!-- Purpose: Modifies parameters for accredited suppliers. Pre-filled with     -->
    <!--          Hindustan Silver Refinery (SUP-01) data for instant editing.       -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="editSupplierModal" tabindex="-1" aria-labelledby="editSupplierModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <!-- Modal Header -->
                <div class="modal-header">
                    <h5 class="modal-title" id="editSupplierModalLabel">Edit Supplier Details &mdash; Hindustan Silver Refinery (SUP-01)</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <!-- Modal Body: Pre-filled with Hindustan Silver Refinery data -->
                <div class="modal-body">
                    <!-- Row 1: Supplier Name & Location -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupName">Supplier Name *</label>
                            <input type="text" id="txtEditSupName" class="form-control" value="Hindustan Silver Refinery" required />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupLocation">Location (City, Country / State) *</label>
                            <input type="text" id="txtEditSupLocation" class="form-control" value="Mumbai, MH" required />
                        </div>
                    </div>

                    <!-- Row 2: Contact Person & Phone -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupContact">Contact Person *</label>
                            <input type="text" id="txtEditSupContact" class="form-control" value="Rajesh Verma" required />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupPhone">Contact Phone *</label>
                            <input type="text" id="txtEditSupPhone" class="form-control" value="+91 98200 44881" required />
                        </div>
                    </div>

                    <!-- Row 3: Payment Terms, Average Purity & Next Delivery -->
                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="ddlEditSupTerms">Payment Terms *</label>
                            <select id="ddlEditSupTerms" class="form-control">
                                <option value="Net 30" selected="selected">Net 30</option>
                                <option value="Net 45">Net 45</option>
                                <option value="Net 60">Net 60</option>
                                <option value="Advance">Advance</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupPurity">Avg. Assay Purity (%) *</label>
                            <input type="number" id="txtEditSupPurity" class="form-control" value="99.91" step="0.01" min="90.00" max="100.00" required />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupNextDelivery">Next Delivery Date</label>
                            <input type="date" id="txtEditSupNextDelivery" class="form-control" value="2026-08-14" />
                        </div>
                    </div>

                    <!-- Row 4: Operational Status & Rating -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="ddlEditSupStatus">Vendor Status *</label>
                            <select id="ddlEditSupStatus" class="form-control">
                                <option value="Active" selected="selected">Active</option>
                                <option value="Inactive">Inactive</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditSupRating">Quality Rating</label>
                            <input type="number" id="txtEditSupRating" class="form-control" value="4.8" step="0.1" min="1.0" max="5.0" />
                        </div>
                    </div>

                    <!-- Workshop Details Section -->
                    <div class="workshop-section">
                        <div class="workshop-label">REFINERY &amp; WORKSHOP DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtEditSupFacility">Refinery Facility / Smelter Unit</label>
                                <input type="text" id="txtEditSupFacility" class="form-control" value="Mumbai Central Refinery Unit #3" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditSupInspector">Assay Inspector / QA Officer</label>
                                <input type="text" id="txtEditSupInspector" class="form-control" value="Dr. S. Nambiar" />
                            </div>
                        </div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtEditSupCapacity">Monthly Ingot Allocation Capacity (kg)</label>
                                <input type="number" id="txtEditSupCapacity" class="form-control" value="1500" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditSupNotes">Refinery Notes &amp; Hallmark Standards</label>
                                <input type="text" id="txtEditSupNotes" class="form-control" value="Primary accredited vendor for 999.0+ fine silver bullion bars. Guaranteed fire assay certificates with each batch." />
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Modal Footer -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary" onclick="alert('Supplier vendor information updated successfully.');" data-bs-dismiss="modal">
                        Update Supplier
                    </button>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
