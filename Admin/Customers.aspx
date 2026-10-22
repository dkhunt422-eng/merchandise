<%@ Page Title="Customer Management | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Customers.aspx.cs" Inherits="merchandise.Admin.Customers" %>

<%--
    ========================================================================
    VALIDATION STRATEGY &mdash; Customers.aspx
    All form validation uses ASP.NET server-side controls ONLY.
    No HTML5 required attributes. No custom JavaScript validation.
    Validators:  RequiredFieldValidator, RegularExpressionValidator, ValidationSummary
    ValidationGroup="AddCustGroup" scopes validators to the Add Customer modal ONLY.
    ========================================================================
--%>

<%-- HeadContent: Adds page-specific CSS including validator error styles --%>
<asp:Content ID="HeadContentCust" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        /* .field-validator: Inline error text shown below each invalid field */
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        /* .validation-summary-errors: Summary box at top of modal listing all errors */
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="ContentCustomers" ContentPlaceHolderID="MainContent" runat="server">
    <!-- ========================================================================== -->
    <!-- PAGE HEADER / STATS ROW                                                    -->
    <!-- Purpose: Display high-level Key Performance Indicators (KPIs) summarizing  -->
    <!--          client count, credit exposure, and bullion transaction volume.     -->
    <!-- Why it exists: Provides executive staff with immediate visibility into     -->
    <!--                accounts receivable exposure and physical silver flow.      -->
    <!-- ========================================================================== -->
    <div class="stats-row">
        <!-- KPI Card 1: Total Onboarded Clients (Blue) -->
        <div class="stat-card blue">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg></div>
            <div class="stat-label">TOTAL CLIENTS</div>
            <div class="stat-value blue">7</div>
            <div class="stat-sub">Verified institutional accounts</div>
        </div>

        <!-- KPI Card 2: Clients with Pending Balances (Purple) -->
        <div class="stat-card purple">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 3v18M3 7l9-4 9 4M3 7l3 9a3 3 0 0 0 6 0L9 7M15 7l3 9a3 3 0 0 0 6 0l-3-9"/></svg></div>
            <div class="stat-label">WITH BALANCE</div>
            <div class="stat-value purple">4</div>
            <div class="stat-sub">Active credit accounts</div>
        </div>

        <!-- KPI Card 3: Total Outstanding Uncollected Dues (Orange) -->
        <div class="stat-card orange">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path d="M16 8h-6a2 2 0 1 0 0 4h4a2 2 0 1 1 0 4H8M12 6v2M12 16v2"/></svg></div>
            <div class="stat-label">OUTSTANDING</div>
            <div class="stat-value orange">&#8377;4.42 L</div>
            <div class="stat-sub">Pending accounts receivable</div>
        </div>

        <!-- KPI Card 4: Aggregate Volume Traded (Green) -->
        <div class="stat-card green">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"/><polyline points="3.27 6.96 12 12.01 20.73 6.96"/><line x1="12" y1="22.08" x2="12" y2="12"/></svg></div>
            <div class="stat-label">TOTAL VOLUME</div>
            <div class="stat-value green">3012 kg</div>
            <div class="stat-sub">Fine silver traded lifetime</div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- SECTION: DATA TABLE CONTAINER & TOOLBAR                                    -->
    <!-- Purpose: Houses client search, date interval filters, action triggers,      -->
    <!--          and the primary client tabular ledger.                            -->
    <!-- ========================================================================== -->
    <div class="data-table-wrap">
        <!-- Table Toolbar: Search bar and Modal Launcher -->
        <div class="table-toolbar">
            <!-- Search Input: Target for real-time keyup filter in silvercore.js (cust-search -> customers-table) -->
            <div class="search-input-wrap" style="width: 320px;">
                <span class="search-icon"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg></span>
                <input type="text" id="cust-search" placeholder="Search customer, contact person, city, code..." />
            </div>

            <!-- Action Toolbar: Opens Add Customer Modal -->
            <div style="display: flex; gap: 10px; align-items: center;">
                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addCustomerModal">
                    <span style="font-size: 16px; line-height: 1;">+</span> Add Customer
                </button>
            </div>
        </div>

        <!-- Date Filter Sub-Bar: Enables filtering client activity by date range -->
        <div class="date-filter-row">
            <span class="filter-label">Onboarding Range:</span>
            <input type="date" class="form-control" style="width: 160px;" value="2026-01-01" />
            <span class="filter-label" style="font-weight: 400; text-transform: lowercase;">to</span>
            <input type="date" class="form-control" style="width: 160px;" value="2026-10-16" />
            <button type="button" class="btn btn-secondary btn-sm">Filter</button>
            <button type="button" class="btn btn-icon btn-sm" title="Reset date filters">&#8634; Reset</button>
        </div>

        <!-- Primary Client Table: ID matches silvercore.js filterTable('cust-search', 'customers-table') -->
        <table class="data-table" id="customers-table">
            <thead>
                <tr>
                    <th>CUSTOMER</th>
                    <th>CONTACT</th>
                    <th>CITY</th>
                    <th>PHONE</th>
                    <th>VOLUME (KG)</th>
                    <th>OUTSTANDING</th>
                    <th style="text-align: right;">ACTION</th>
                </tr>
            </thead>
            <tbody>
                <!-- Row 1: Priya Ornaments Pvt Ltd -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init purple">P</div>
                            <div>
                                <div class="cell-primary">Priya Ornaments Pvt Ltd</div>
                                <div class="cell-secondary">C-1021</div>
                            </div>
                        </div>
                    </td>
                    <td>Priya Mehta</td>
                    <td>Mumbai</td>
                    <td>+91 98200 11234</td>
                    <td>482.4</td>
                    <td><span class="cell-amount red">&#8377;1,24,000</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#customerDetailModal">
                            View &rarr;
                        </button>
                    </td>
                </tr>

                <!-- Row 2: Raj Silver House -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init green">R</div>
                            <div>
                                <div class="cell-primary">Raj Silver House</div>
                                <div class="cell-secondary">C-1022</div>
                            </div>
                        </div>
                    </td>
                    <td>Rajesh Kumar</td>
                    <td>Jaipur</td>
                    <td>+91 98100 44567</td>
                    <td>218.6</td>
                    <td><span class="cell-amount green">Nil</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#customerDetailModal">
                            View &rarr;
                        </button>
                    </td>
                </tr>

                <!-- Row 3: Anand Jewellers -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init teal">A</div>
                            <div>
                                <div class="cell-primary">Anand Jewellers</div>
                                <div class="cell-secondary">C-1023</div>
                            </div>
                        </div>
                    </td>
                    <td>Deepa Anand</td>
                    <td>Chennai</td>
                    <td>+97300 77890</td>
                    <td>631.2</td>
                    <td><span class="cell-amount red">&#8377;87,500</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#customerDetailModal">
                            View &rarr;
                        </button>
                    </td>
                </tr>

                <!-- Row 4: Sunshine Exports -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init orange">S</div>
                            <div>
                                <div class="cell-primary">Sunshine Exports</div>
                                <div class="cell-secondary">C-1024</div>
                            </div>
                        </div>
                    </td>
                    <td>Harish Soni</td>
                    <td>Ahmedabad</td>
                    <td>+99004 23456</td>
                    <td>95.8</td>
                    <td><span class="cell-amount red">&#8377;32,400</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#customerDetailModal">
                            View &rarr;
                        </button>
                    </td>
                </tr>

                <!-- Row 5: Heritage Silverware Co. -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init blue">H</div>
                            <div>
                                <div class="cell-primary">Heritage Silverware Co.</div>
                                <div class="cell-secondary">C-1025</div>
                            </div>
                        </div>
                    </td>
                    <td>Meena Iyer</td>
                    <td>Bengaluru</td>
                    <td>+96700 88901</td>
                    <td>344.1</td>
                    <td><span class="cell-amount green">Nil</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#customerDetailModal">
                            View &rarr;
                        </button>
                    </td>
                </tr>

                <!-- Row 6: Nakoda Silver Traders -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init red">N</div>
                            <div>
                                <div class="cell-primary">Nakoda Silver Traders</div>
                                <div class="cell-secondary">C-1026</div>
                            </div>
                        </div>
                    </td>
                    <td>Vikram Nakoda</td>
                    <td>Surat</td>
                    <td>+90000 55321</td>
                    <td>527.9</td>
                    <td><span class="cell-amount red">&#8377;1,98,600</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#customerDetailModal">
                            View &rarr;
                        </button>
                    </td>
                </tr>

                <!-- Row 7: S.K. Bullion Corp. -->
                <tr>
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init purple">S</div>
                            <div>
                                <div class="cell-primary">S.K. Bullion Corp.</div>
                                <div class="cell-secondary">C-1027</div>
                            </div>
                        </div>
                    </td>
                    <td>Santosh Kapoor</td>
                    <td>New Delhi</td>
                    <td>+98800 66431</td>
                    <td>712.3</td>
                    <td><span class="cell-amount green">Nil</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#customerDetailModal">
                            View &rarr;
                        </button>
                    </td>
                </tr>
            </tbody>
        </table>

        <!-- Table Footer: Display row count and summary status -->
        <div class="table-footer">
            Showing 7 clients
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 1: ADD CUSTOMER MODAL                                                -->
    <!-- Trigger: "+ Add Customer" button in table toolbar                          -->
    <!-- Purpose: Collects company identification, financial exposure parameters,   -->
    <!--          and linked workshop/bench details for new client onboarding.       -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="addCustomerModal" tabindex="-1" aria-labelledby="addCustomerModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <!-- Modal Header: Title and standard dismiss button -->
                <div class="modal-header">
                    <h5 class="modal-title" id="addCustomerModalLabel">Add New Customer Account</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <!-- Modal Body: Customer registration form fields -->
                <div class="modal-body">

                    <%--
                        VALIDATION SUMMARY (asp:ValidationSummary)
                        Collects all error messages from every validator in "AddCustGroup"
                        and displays them at the top of the modal body as a bulleted list.
                    --%>
                    <asp:ValidationSummary ID="vsAddCust" runat="server"
                        ValidationGroup="AddCustGroup"
                        ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <!-- Row 1: Company Name & Contact Person -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustCompany">Company Name *</label>
                            <%-- asp:TextBox: replaces plain <input>; server control participates in .NET validation --%>
                            <asp:TextBox ID="txtAddCustCompany" runat="server"
                                CssClass="form-control"
                                placeholder="e.g. Acme Bullion &amp; Jewels Pvt Ltd" />
                            <%-- RequiredFieldValidator: Company Name must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddCustCompany" runat="server"
                                ControlToValidate="txtAddCustCompany"
                                ValidationGroup="AddCustGroup"
                                ErrorMessage="Company Name is required."
                                Text="&#9888; Company Name is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustContact">Contact Person *</label>
                            <asp:TextBox ID="txtAddCustContact" runat="server"
                                CssClass="form-control"
                                placeholder="e.g. Ramesh Patel" />
                            <%-- RequiredFieldValidator: Contact Person must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddCustContact" runat="server"
                                ControlToValidate="txtAddCustContact"
                                ValidationGroup="AddCustGroup"
                                ErrorMessage="Contact Person name is required."
                                Text="&#9888; Contact Person is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <!-- Row 2: City, Phone & Email -->
                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustCity">City *</label>
                            <asp:TextBox ID="txtAddCustCity" runat="server"
                                CssClass="form-control" placeholder="e.g. Mumbai" />
                            <%-- RequiredFieldValidator: city must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddCustCity" runat="server"
                                ControlToValidate="txtAddCustCity"
                                ValidationGroup="AddCustGroup"
                                ErrorMessage="City is required."
                                Text="&#9888; City is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustPhone">Phone Number *</label>
                            <%-- Phone: asp:TextBox allows attaching server validators --%>
                            <asp:TextBox ID="txtAddCustPhone" runat="server"
                                CssClass="form-control" placeholder="+91 98XXX XXXXX" />
                            <%-- RequiredFieldValidator: phone must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddCustPhone" runat="server"
                                ControlToValidate="txtAddCustPhone"
                                ValidationGroup="AddCustGroup"
                                ErrorMessage="Phone number is required."
                                Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <%--
                                RegularExpressionValidator: checks phone format.
                                Pattern allows digits, spaces, +, -, and parentheses.
                            --%>
                            <asp:RegularExpressionValidator ID="revAddCustPhone" runat="server"
                                ControlToValidate="txtAddCustPhone"
                                ValidationGroup="AddCustGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,20}$"
                                ErrorMessage="Enter a valid phone number."
                                Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddCustEmail">Email Address *</label>
                            <%-- Email: TextMode="Email" renders as <input type="email"> --%>
                            <asp:TextBox ID="txtAddCustEmail" runat="server"
                                TextMode="Email"
                                CssClass="form-control" placeholder="contact@company.com" />
                            <%-- RequiredFieldValidator: email must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddCustEmail" runat="server"
                                ControlToValidate="txtAddCustEmail"
                                ValidationGroup="AddCustGroup"
                                ErrorMessage="Email address is required."
                                Text="&#9888; Email is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <%--
                                RegularExpressionValidator: validates standard email format.
                                ValidationExpression uses RFC-compatible email regex.
                            --%>
                            <asp:RegularExpressionValidator ID="revAddCustEmail" runat="server"
                                ControlToValidate="txtAddCustEmail"
                                ValidationGroup="AddCustGroup"
                                ValidationExpression="^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$"
                                ErrorMessage="Enter a valid email address."
                                Text="&#9888; Enter a valid email address."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <!-- Row 3: Initial Financial & Volume Ledger -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtOutstanding">Outstanding Balance (&#8377;)</label>
                            <input type="number" id="txtOutstanding" class="form-control" placeholder="0" min="0" value="0" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtTotalVolume">Total Volume (KG)</label>
                            <input type="number" id="txtTotalVolume" class="form-control" placeholder="0.0" step="0.1" min="0" value="0.0" />
                        </div>
                    </div>

                    <!-- SECTION: WORKSHOP DETAILS                                         -->
                    <!-- Purpose: Maps customer orders to specific fabrication workshops,  -->
                    <!--          quality appraisers, and processing bench lines.           -->
                    <div class="workshop-section">
                        <div class="workshop-label">WORKSHOP &amp; ASSIGNMENT DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="ddlWorkshop">Assigned Workshop / Facility</label>
                                <select id="ddlWorkshop" class="form-control">
                                    <option value="Central-Refinery">Central Refinery Workshop (Unit A)</option>
                                    <option value="Casting-Floor">Precision Casting &amp; Stamping (Unit B)</option>
                                    <option value="Artisan-Guild">Artisan Handcraft Guild (Unit C)</option>
                                    <option value="Hallmark-Vault">Security Vault &amp; Assay Section</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtSupervisor">Workshop Supervisor</label>
                                <input type="text" id="txtSupervisor" class="form-control" placeholder="e.g. Ramesh Nair (Operations)" />
                            </div>
                        </div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtBenchId">Bench / Station ID</label>
                                <input type="text" id="txtBenchId" class="form-control" placeholder="e.g. BNCH-04 / Casting Line 2" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtWorkshopNotes">Workshop Notes / Handling Instructions</label>
                                <input type="text" id="txtWorkshopNotes" class="form-control" placeholder="e.g. Requires laser hallmark verification" />
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Modal Footer: Action triggers -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <%--
                        asp:Button with ValidationGroup="AddCustGroup":
                        - CausesValidation="true" (default) triggers all validators in "AddCustGroup"
                        - ASP.NET auto-generates client-side JS validation that runs BEFORE postback
                        - If any validator fails, the modal stays open and errors show inline
                        - If all pass, server-side Page.IsValid = true in btnAddCust_Click handler
                    --%>
                    <asp:Button ID="btnAddCust" runat="server"
                        Text="Add Customer"
                        CssClass="btn btn-primary"
                        ValidationGroup="AddCustGroup"
                        CausesValidation="true"
                        OnClick="btnAddCust_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 2: CUSTOMER DETAIL MODAL                                             -->
    <!-- Trigger: "View &rarr;" button on any client table row                           -->
    <!-- Purpose: In-depth inspect panel for Priya Ornaments Pvt Ltd (C-1021)       -->
    <!--          showing contact meta, credit status, and complete order history.   -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="customerDetailModal" tabindex="-1" aria-labelledby="customerDetailModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-xl modal-dialog-centered">
            <div class="modal-content">
                <!-- Modal Header: Displays client identity banner and action controls -->
                <div class="modal-header">
                    <div class="customer-detail-header" style="margin-bottom: 0; padding-bottom: 0; border-bottom: none; width: 100%;">
                        <div class="avatar-init purple" style="width: 46px; height: 46px; font-size: 18px;">P</div>
                        <div style="flex: 1;">
                            <div style="display: flex; align-items: center; justify-content: space-between;">
                                <div>
                                    <h4 class="modal-title" style="font-size: 18px; margin-bottom: 2px;">Priya Ornaments Pvt Ltd</h4>
                                    <div style="font-size: 12.5px; color: var(--text-secondary);">Mumbai &middot; Client Code: C-1021</div>
                                </div>
                                <!-- Modal Action Buttons -->
                                <div style="display: flex; gap: 8px; align-items: center;">
                                    <button type="button" class="btn-download" onclick="alert('Downloading Statement for Priya Ornaments Pvt Ltd...');">
                                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:4px;"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg> Download Statement
                                    </button>
                                    <button type="button" class="btn btn-secondary btn-sm" onclick="alert('Opening customer profile editor...');">
                                        <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="vertical-align:middle;margin-right:4px;"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg> Edit
                                    </button>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close" style="margin-left: 6px;"></button>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Modal Body: Meta grid & transaction ledger -->
                <div class="modal-body">
                    <!-- Customer Meta Grid (5 columns as configured in site.css) -->
                    <div class="customer-meta-grid">
                        <div class="meta-item">
                            <label>CONTACT PERSON</label>
                            <span>Priya Mehta</span>
                        </div>
                        <div class="meta-item">
                            <label>PHONE</label>
                            <span>+91 98200 11234</span>
                        </div>
                        <div class="meta-item">
                            <label>EMAIL</label>
                            <span>priya@priyaornaments.com</span>
                        </div>
                        <div class="meta-item">
                            <label>TOTAL VOLUME</label>
                            <span>482.4 kg</span>
                        </div>
                        <div class="meta-item">
                            <label>OUTSTANDING</label>
                            <span class="red">&#8377;1,24,000</span>
                        </div>
                    </div>

                    <!-- Order History Section -->
                    <div style="margin-top: 24px;">
                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px;">
                            <div>
                                <h5 style="font-size: 14px; font-weight: 700; margin: 0; color: var(--text-primary);">Order History</h5>
                                <div style="font-size: 11.5px; color: var(--text-secondary); margin-top: 2px;">Past bullion dispatches and invoice settlement records</div>
                            </div>
                            <!-- Inline search & date filters for order history -->
                            <div style="display: flex; gap: 8px; align-items: center;">
                                <div class="search-input-wrap" style="width: 200px;">
                                    <span class="search-icon"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg></span>
                                    <input type="text" placeholder="Search order ID or item..." style="font-size: 12px; padding-top: 5px; padding-bottom: 5px;" />
                                </div>
                                <input type="date" class="form-control" value="2026-06-01" style="font-size: 12px; padding: 5px 8px; width: 130px;" />
                                <input type="date" class="form-control" value="2026-07-31" style="font-size: 12px; padding: 5px 8px; width: 130px;" />
                            </div>
                        </div>

                        <!-- Orders Table -->
                        <div class="data-table-wrap" style="border: 1px solid var(--border);">
                            <table class="data-table">
                                <thead>
                                    <tr>
                                        <th>ORDER ID</th>
                                        <th>DATE</th>
                                        <th>ITEMS / DESCRIPTION</th>
                                        <th>TOTAL AMOUNT</th>
                                        <th>FULFILLMENT</th>
                                        <th>PAYMENT</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <!-- Order 1: ORD-8841 -->
                                    <tr>
                                        <td class="cell-primary">ORD-8841</td>
                                        <td>2026-07-28</td>
                                        <td>Fine Silver Bars (12kg)</td>
                                        <td class="cell-amount">&#8377;36,800</td>
                                        <td><span class="badge badge-success">Delivered</span></td>
                                        <td><span class="badge badge-success">Paid</span></td>
                                    </tr>

                                    <!-- Order 2: ORD-8762 -->
                                    <tr>
                                        <td class="cell-primary">ORD-8762</td>
                                        <td>2026-07-10</td>
                                        <td>925 Sterling Chain Bulk</td>
                                        <td class="cell-amount">&#8377;58,400</td>
                                        <td><span class="badge badge-success">Delivered</span></td>
                                        <td><span class="badge badge-success">Paid</span></td>
                                    </tr>

                                    <!-- Order 3: ORD-8690 -->
                                    <tr>
                                        <td class="cell-primary">ORD-8690</td>
                                        <td>2026-06-24</td>
                                        <td>Fine Silver Bar 1kg &times;15</td>
                                        <td class="cell-amount">&#8377;46,200</td>
                                        <td><span class="badge badge-success">Delivered</span></td>
                                        <td><span class="badge badge-danger">Unpaid</span></td>
                                    </tr>

                                    <!-- Order 4: ORD-8601 -->
                                    <tr>
                                        <td class="cell-primary">ORD-8601</td>
                                        <td>2026-06-05</td>
                                        <td>Silver Granules 8kg</td>
                                        <td class="cell-amount">&#8377;77,800</td>
                                        <td><span class="badge badge-success">Delivered</span></td>
                                        <td><span class="badge badge-danger">Unpaid</span></td>
                                    </tr>
                                </tbody>
                            </table>
                            <!-- Order history summary footer -->
                            <div class="table-footer" style="display: flex; justify-content: space-between; align-items: center; font-weight: 600;">
                                <span>4 orders</span>
                                <span>Total: &#8377;2,19,200</span>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Modal Footer -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
