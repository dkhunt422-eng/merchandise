<%@ Page Title="Workforce Management | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Workforce.aspx.cs" Inherits="merchandise.Admin.Workforce" %>

<%--
    VALIDATION STRATEGY &mdash; Workforce.aspx
    All form validation uses ASP.NET server-side controls ONLY.
    Validators: RequiredFieldValidator, RegularExpressionValidator, ValidationSummary
    ValidationGroup="AddEmpGroup" scopes validators to the Add Employee modal.
--%>

<%-- HeadContent: Page-specific CSS for ASP.NET validator error display --%>
<asp:Content ID="HeadContentWork" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        /* .field-validator: Inline red error text shown below each invalid asp:TextBox field */
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        /* .validation-summary-errors: Summary box listing all validation errors at modal top */
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="ContentWorkforce" ContentPlaceHolderID="MainContent" runat="server">
    <!-- ========================================================================== -->
    <!-- SECTION: KPI SUMMARY METRIC CARDS                                         -->
    <!-- Purpose: Provides real-time attendance, operational readiness, and staffing-->
    <!--          breakdowns for the current trading day.                           -->
    <!-- Educational Context: Precious metals vaults and casting floors require     -->
    <!--                      strict dual-control personnel presence to ensure both -->
    <!--                      security protocols and assay integrity.               -->
    <!-- ========================================================================== -->
    <div class="stats-row">
        <!-- KPI Card 1: Total Staff (Blue) -->
        <div class="stat-card blue">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg></div>
            <div class="stat-label">TOTAL STAFF</div>
            <div class="stat-value blue">10</div>
            <div class="stat-sub">Friday 16 October</div>
        </div>

        <!-- KPI Card 2: Present Staff Today (Green) -->
        <div class="stat-card green">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></div>
            <div class="stat-label">PRESENT TODAY</div>
            <div class="stat-value green">8</div>
            <div class="stat-sub">80% on-duty operational strength</div>
        </div>

        <!-- KPI Card 3: Staff On Leave (Orange) -->
        <div class="stat-card orange">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/><line x1="8" y1="14" x2="16" y2="14"/></svg></div>
            <div class="stat-label">ON LEAVE</div>
            <div class="stat-value orange">1</div>
            <div class="stat-sub">Approved annual / sick leave</div>
        </div>

        <!-- KPI Card 4: Unexcused Absent (Red) -->
        <div class="stat-card red">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg></div>
            <div class="stat-label">ABSENT</div>
            <div class="stat-value red">1</div>
            <div class="stat-sub">Requires supervisor review</div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- SECTION: DATA TABLE CONTAINER & CONTROLS                                   -->
    <!-- Purpose: Encloses department filter tabs, search controls, and employee    -->
    <!--          tabular ledger with live department and keyword filtering.        -->
    <!-- ========================================================================== -->
    <div class="data-table-wrap">
        <!-- ====================================================================== -->
        <!-- DEPARTMENT FILTER TABS                                                 -->
        <!-- Handled via initDeptTabs() in silvercore.js                            -->
        <!-- Switches active class and filters table rows matching data-dept        -->
        <!-- ====================================================================== -->
        <div class="dept-tabs">
            <button type="button" class="dept-tab active" data-dept="all">
                All <span class="count">10</span>
            </button>
            <button type="button" class="dept-tab" data-dept="Operations">
                Operations <span class="count">2</span>
            </button>
            <button type="button" class="dept-tab" data-dept="Quality">
                Quality <span class="count">2</span>
            </button>
            <button type="button" class="dept-tab" data-dept="Sales">
                Sales <span class="count">2</span>
            </button>
            <button type="button" class="dept-tab" data-dept="Security">
                Security <span class="count">2</span>
            </button>
            <button type="button" class="dept-tab" data-dept="Finance">
                Finance <span class="count">1</span>
            </button>
            <button type="button" class="dept-tab" data-dept="Technology">
                Technology <span class="count">1</span>
            </button>
        </div>

        <!-- Table Toolbar: Search bar, department dropdown, and Add Employee trigger -->
        <div class="table-toolbar">
            <!-- Keyword search: Managed by silvercore.js filterTable('emp-search', 'workforce-table') -->
            <div class="search-input-wrap" style="width: 320px;">
                <span class="search-icon"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg></span>
                <input type="text" id="emp-search" placeholder="Search employee name, role, ID, phone..." />
            </div>

            <!-- Toolbar Actions: Department selector and Add Employee modal button -->
            <div style="display: flex; gap: 10px; align-items: center;">
                <select id="ddlToolbarDept" class="form-control" style="width: 170px;" onchange="var tab = document.querySelector('.dept-tab[data-dept=\'' + this.value + '\']'); if(tab) tab.click();">
                    <option value="all">All Departments</option>
                    <option value="Operations">Operations (2)</option>
                    <option value="Quality">Quality (2)</option>
                    <option value="Sales">Sales (2)</option>
                    <option value="Security">Security (2)</option>
                    <option value="Finance">Finance (1)</option>
                    <option value="Technology">Technology (1)</option>
                </select>

                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addEmpModal">
                    <span style="font-size: 16px; line-height: 1;">+</span> Add Employee
                </button>
            </div>
        </div>

        <!-- Date Filter Sub-Bar: Shifts & Attendance Logging -->
        <div class="date-filter-row">
            <span class="filter-label">Shift Date:</span>
            <input type="date" class="form-control" style="width: 160px;" value="2026-10-16" />
            <span class="filter-label" style="margin-left: 8px;">Shift Timing:</span>
            <select class="form-control" style="width: 150px;">
                <option value="all">All Shifts</option>
                <option value="morning">07:00&ndash;15:00</option>
                <option value="general">09:00&ndash;18:00</option>
                <option value="finance">09:30&ndash;18:30</option>
                <option value="evening">10:00&ndash;19:00</option>
                <option value="night">15:00&ndash;23:00</option>
            </select>
            <button type="button" class="btn btn-secondary btn-sm">Filter</button>
            <button type="button" class="btn btn-icon btn-sm" title="Reset date filters">&#8634; Reset</button>
        </div>

        <!-- Primary Workforce Data Table: ID matches silvercore.js filterTable('emp-search', 'workforce-table') -->
        <table class="data-table" id="workforce-table">
            <thead>
                <tr>
                    <th>EMPLOYEE</th>
                    <th>ROLE</th>
                    <th>DEPARTMENT</th>
                    <th>SHIFT</th>
                    <th>PHONE</th>
                    <th>JOINED</th>
                    <th>ATTENDANCE</th>
                    <th style="text-align: right;">ACTION</th>
                </tr>
            </thead>
            <tbody>
                <!-- Employee 1: Ramesh Nair (EMP-001) - Operations -->
                <tr class="emp-row" data-dept="Operations">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init blue">RN</div>
                            <div>
                                <div class="cell-primary">Ramesh Nair</div>
                                <div class="cell-secondary">EMP-001</div>
                            </div>
                        </div>
                    </td>
                    <td>Floor Manager</td>
                    <td><span class="dept-operations">Operations</span></td>
                    <td>09:00&ndash;18:00</td>
                    <td>+91 98200 33001</td>
                    <td>2019-03-15</td>
                    <td><span class="badge badge-success">Present</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Employee 2: Shalini Patel (EMP-002) - Quality -->
                <tr class="emp-row" data-dept="Quality">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init purple">SP</div>
                            <div>
                                <div class="cell-primary">Shalini Patel</div>
                                <div class="cell-secondary">EMP-002</div>
                            </div>
                        </div>
                    </td>
                    <td>Head Appraiser</td>
                    <td><span class="dept-quality">Quality</span></td>
                    <td>09:00&ndash;18:00</td>
                    <td>+91 98100 44002</td>
                    <td>2021-06-01</td>
                    <td><span class="badge badge-success">Present</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Employee 3: Kiran Joshi (EMP-003) - Sales -->
                <tr class="emp-row" data-dept="Sales">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init green">KJ</div>
                            <div>
                                <div class="cell-primary">Kiran Joshi</div>
                                <div class="cell-secondary">EMP-003</div>
                            </div>
                        </div>
                    </td>
                    <td>Sales Executive</td>
                    <td><span class="dept-sales">Sales</span></td>
                    <td>10:00&ndash;19:00</td>
                    <td>+91 97200 55003</td>
                    <td>2022-01-10</td>
                    <td><span class="badge badge-success">Present</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Employee 4: Mohammed Farouk (EMP-004) - Security -->
                <tr class="emp-row" data-dept="Security">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init orange">MF</div>
                            <div>
                                <div class="cell-primary">Mohammed Farouk</div>
                                <div class="cell-secondary">EMP-004</div>
                            </div>
                        </div>
                    </td>
                    <td>Security Officer</td>
                    <td><span class="dept-security">Security</span></td>
                    <td>07:00&ndash;15:00</td>
                    <td>+91 99001 66004</td>
                    <td>2020-09-22</td>
                    <td><span class="badge badge-success">Present</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Employee 5: Anita Sharma (EMP-005) - Quality -->
                <tr class="emp-row" data-dept="Quality">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init red">AS</div>
                            <div>
                                <div class="cell-primary">Anita Sharma</div>
                                <div class="cell-secondary">EMP-005</div>
                            </div>
                        </div>
                    </td>
                    <td>Appraiser</td>
                    <td><span class="dept-quality">Quality</span></td>
                    <td>09:00&ndash;18:00</td>
                    <td>+91 90000 77005</td>
                    <td>2023-04-05</td>
                    <td><span class="badge badge-danger">Absent</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Employee 6: Deepak Verma (EMP-006) - Sales -->
                <tr class="emp-row" data-dept="Sales">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init teal">DV</div>
                            <div>
                                <div class="cell-primary">Deepak Verma</div>
                                <div class="cell-secondary">EMP-006</div>
                            </div>
                        </div>
                    </td>
                    <td>Sales Executive</td>
                    <td><span class="dept-sales">Sales</span></td>
                    <td>10:00&ndash;19:00</td>
                    <td>+91 98000 88006</td>
                    <td>2022-11-18</td>
                    <td><span class="badge badge-success">Present</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Employee 7: Preethi Subramaniam (EMP-007) - Finance -->
                <tr class="emp-row" data-dept="Finance">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init red">PS</div>
                            <div>
                                <div class="cell-primary">Preethi Subramaniam</div>
                                <div class="cell-secondary">EMP-007</div>
                            </div>
                        </div>
                    </td>
                    <td>Accountant</td>
                    <td><span class="dept-finance">Finance</span></td>
                    <td>09:30&ndash;18:30</td>
                    <td>+91 96600 99007</td>
                    <td>2021-02-28</td>
                    <td><span class="badge badge-success">Present</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Employee 8: Arun Singh (EMP-008) - Security -->
                <tr class="emp-row" data-dept="Security">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init orange">AS</div>
                            <div>
                                <div class="cell-primary">Arun Singh</div>
                                <div class="cell-secondary">EMP-008</div>
                            </div>
                        </div>
                    </td>
                    <td>Security Officer</td>
                    <td><span class="dept-security">Security</span></td>
                    <td>15:00&ndash;23:00</td>
                    <td>+91 97700 11008</td>
                    <td>2020-07-14</td>
                    <td><span class="badge badge-warning">On Leave</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Employee 9: Leena Kapoor (EMP-009) - Operations -->
                <tr class="emp-row" data-dept="Operations">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init blue">LK</div>
                            <div>
                                <div class="cell-primary">Leena Kapoor</div>
                                <div class="cell-secondary">EMP-009</div>
                            </div>
                        </div>
                    </td>
                    <td>Inventory Clerk</td>
                    <td><span class="dept-operations">Operations</span></td>
                    <td>09:00&ndash;18:00</td>
                    <td>+91 98300 22009</td>
                    <td>2024-01-08</td>
                    <td><span class="badge badge-success">Present</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>

                <!-- Employee 10: Suresh Babu (EMP-010) - Technology -->
                <tr class="emp-row" data-dept="Technology">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init teal">SB</div>
                            <div>
                                <div class="cell-primary">Suresh Babu</div>
                                <div class="cell-secondary">EMP-010</div>
                            </div>
                        </div>
                    </td>
                    <td>IT Administrator</td>
                    <td><span class="dept-technology">Technology</span></td>
                    <td>10:00&ndash;19:00</td>
                    <td>+91 90100 33010</td>
                    <td>2023-08-20</td>
                    <td><span class="badge badge-success">Present</span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" data-bs-toggle="modal" data-bs-target="#editEmpModal">
                            Edit
                        </button>
                    </td>
                </tr>
            </tbody>
        </table>

        <!-- Table Footer: Employee tally summary -->
        <div class="table-footer">
            Showing 10 of 10 employees
        </div>
    </div>

    <!-- MODAL 1: ADD EMPLOYEE MODAL                                                -->
    <!-- Trigger: "+ Add Employee" button in table toolbar                          -->
    <!-- Purpose: Enrolls new operations, quality, sales, security, finance, or     -->
    <!--          technical staff with shift schedules and workshop credentials.    -->
    <%--
        VALIDATION STRATEGY &mdash; Add Employee Modal:
        All validation uses .NET server controls only. No HTML5 required attributes.
        ValidationGroup="AddEmpGroup" scopes validators to this modal only.
    --%>
    <!-- ========================================================================== -->
    <div class="modal fade" id="addEmpModal" tabindex="-1" aria-labelledby="addEmpModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <!-- Modal Header -->
                <div class="modal-header">
                    <h5 class="modal-title" id="addEmpModalLabel">Add New Employee Profile</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <!-- Modal Body: Employee onboarding form -->
                <div class="modal-body">

                    <%--
                        VALIDATION SUMMARY: Collects all "AddEmpGroup" validator error messages
                        and displays them as a bulleted list at the top of the modal.
                    --%>
                    <asp:ValidationSummary ID="vsAddEmp" runat="server"
                        ValidationGroup="AddEmpGroup"
                        ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList"
                        HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <!-- Row 1: Full Name & Role -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpName">Full Name *</label>
                            <%-- asp:TextBox: server control required for .NET validation pipeline --%>
                            <asp:TextBox ID="txtAddEmpName" runat="server"
                                CssClass="form-control"
                                placeholder="e.g. Vikram Malhotra" />
                            <%-- RequiredFieldValidator: Full Name must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddEmpName" runat="server"
                                ControlToValidate="txtAddEmpName"
                                ValidationGroup="AddEmpGroup"
                                ErrorMessage="Employee Full Name is required."
                                Text="&#9888; Full Name is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpRole">Role / Designation *</label>
                            <asp:TextBox ID="txtAddEmpRole" runat="server"
                                CssClass="form-control"
                                placeholder="e.g. Master Goldsmith / Appraiser" />
                            <%-- RequiredFieldValidator: Role / Designation must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddEmpRole" runat="server"
                                ControlToValidate="txtAddEmpRole"
                                ValidationGroup="AddEmpGroup"
                                ErrorMessage="Role / Designation is required."
                                Text="&#9888; Role is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <!-- Row 2: Department, Phone & Shift Timing -->
                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="ddlAddEmpDept">Department *</label>
                            <%-- Department dropdown always has a value &mdash; no validation needed --%>
                            <select id="ddlAddEmpDept" class="form-control">
                                <option value="Operations">Operations</option>
                                <option value="Quality">Quality</option>
                                <option value="Sales">Sales</option>
                                <option value="Security">Security</option>
                                <option value="Finance">Finance</option>
                                <option value="Technology">Technology</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpPhone">Phone Number *</label>
                            <%-- Phone: asp:TextBox for RequiredFieldValidator + RegularExpressionValidator --%>
                            <asp:TextBox ID="txtAddEmpPhone" runat="server"
                                CssClass="form-control"
                                placeholder="+91 98XXX XXXXX" />
                            <%-- RequiredFieldValidator: Phone must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddEmpPhone" runat="server"
                                ControlToValidate="txtAddEmpPhone"
                                ValidationGroup="AddEmpGroup"
                                ErrorMessage="Phone number is required."
                                Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <%--
                                RegularExpressionValidator: phone format check.
                                Accepts digits, +, spaces, dashes, and parentheses.
                                Minimum 7 characters, maximum 25.
                            --%>
                            <asp:RegularExpressionValidator ID="revAddEmpPhone" runat="server"
                                ControlToValidate="txtAddEmpPhone"
                                ValidationGroup="AddEmpGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,25}$"
                                ErrorMessage="Enter a valid phone number."
                                Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlAddEmpShift">Shift Timing *</label>
                            <select id="ddlAddEmpShift" class="form-control">
                                <option value="09:00&ndash;18:00">09:00&ndash;18:00 (General Shift)</option>
                                <option value="10:00&ndash;19:00">10:00&ndash;19:00 (Sales Shift)</option>
                                <option value="07:00&ndash;15:00">07:00&ndash;15:00 (Early Shift)</option>
                                <option value="15:00&ndash;23:00">15:00&ndash;23:00 (Evening Shift)</option>
                                <option value="09:30&ndash;18:30">09:30&ndash;18:30 (Finance Shift)</option>
                            </select>
                        </div>
                    </div>

                    <!-- Row 3: Date Joined & Initial Attendance -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpJoined">Date Joined *</label>
                            <%-- Date Joined: asp:TextBox so RequiredFieldValidator can attach --%>
                            <asp:TextBox ID="txtAddEmpJoined" runat="server"
                                TextMode="Date"
                                CssClass="form-control"
                                Text="2026-10-18" />
                            <%-- RequiredFieldValidator: Date Joined must not be blank --%>
                            <asp:RequiredFieldValidator ID="rfvAddEmpJoined" runat="server"
                                ControlToValidate="txtAddEmpJoined"
                                ValidationGroup="AddEmpGroup"
                                ErrorMessage="Date Joined is required."
                                Text="&#9888; Date Joined is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlAddEmpAttendance">Initial Attendance Status *</label>
                            <select id="ddlAddEmpAttendance" class="form-control">
                                <option value="Present" selected="selected">Present</option>
                                <option value="On Leave">On Leave</option>
                                <option value="Absent">Absent</option>
                            </select>
                        </div>
                    </div>

                    <!-- SECTION: WORKSHOP DETAILS                                         -->
                    <!-- Purpose: Assigns workstation, security clearance level, and mentor -->
                    <div class="workshop-section">
                        <div class="workshop-label">WORKSHOP &amp; CLEARANCE DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtAddEmpWorkshop">Assigned Workshop / Section</label>
                                <input type="text" id="txtAddEmpWorkshop" class="form-control" placeholder="e.g. Main Ingot Melting &amp; Assay Floor" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddEmpStation">Station / Bench ID</label>
                                <input type="text" id="txtAddEmpStation" class="form-control" placeholder="e.g. BNCH-OP-03" />
                            </div>
                        </div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtAddEmpSupervisor">Supervisor / Reporting Mentor</label>
                                <input type="text" id="txtAddEmpSupervisor" class="form-control" placeholder="e.g. Ramesh Nair (Floor Manager)" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="ddlAddEmpClearance">Access Clearance Level</label>
                                <select id="ddlAddEmpClearance" class="form-control">
                                    <option value="Level 1">Level 1 &mdash; General Facilities Access</option>
                                    <option value="Level 2">Level 2 &mdash; Quality Lab &amp; Workshop Floor</option>
                                    <option value="Level 3">Level 3 &mdash; Unrestricted High-Value Vault Access</option>
                                </select>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpNotes">Security &amp; Competency Notes</label>
                            <input type="text" id="txtAddEmpNotes" class="form-control" placeholder="e.g. Certified for X-ray fluorescence spectrometry operation" />
                        </div>
                    </div>
                </div>

                <!-- Modal Footer -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <%--
                        asp:Button: ValidationGroup="AddEmpGroup" fires all validators in the group.
                        - Client-side: errors display inline in modal (modal stays open).
                        - Server-side: btnAddEmp_Click only runs if Page.IsValid = true.
                    --%>
                    <asp:Button ID="btnAddEmp" runat="server"
                        Text="Add Employee"
                        CssClass="btn btn-primary"
                        ValidationGroup="AddEmpGroup"
                        CausesValidation="true"
                        OnClick="btnAddEmp_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 2: EDIT EMPLOYEE MODAL                                               -->
    <!-- Trigger: "Edit" button on any workforce table row                          -->
    <!-- Purpose: Enables updates to shift allocations, department re-assignments,  -->
    <!--          and attendance status. Pre-filled with Ramesh Nair (EMP-001) data.-->
    <!-- ========================================================================== -->
    <div class="modal fade" id="editEmpModal" tabindex="-1" aria-labelledby="editEmpModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <!-- Modal Header -->
                <div class="modal-header">
                    <h5 class="modal-title" id="editEmpModalLabel">Edit Employee &mdash; Ramesh Nair (EMP-001)</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <!-- Modal Body: Pre-filled with Ramesh Nair data -->
                <div class="modal-body">
                    <!-- Row 1: Full Name & Role -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpName">Full Name *</label>
                            <input type="text" id="txtEditEmpName" class="form-control" value="Ramesh Nair" required />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpRole">Role / Designation *</label>
                            <input type="text" id="txtEditEmpRole" class="form-control" value="Floor Manager" required />
                        </div>
                    </div>

                    <!-- Row 2: Department, Phone & Shift Timing -->
                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="ddlEditEmpDept">Department *</label>
                            <select id="ddlEditEmpDept" class="form-control">
                                <option value="Operations" selected="selected">Operations</option>
                                <option value="Quality">Quality</option>
                                <option value="Sales">Sales</option>
                                <option value="Security">Security</option>
                                <option value="Finance">Finance</option>
                                <option value="Technology">Technology</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpPhone">Phone Number *</label>
                            <input type="text" id="txtEditEmpPhone" class="form-control" value="+91 98200 33001" required />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlEditEmpShift">Shift Timing *</label>
                            <select id="ddlEditEmpShift" class="form-control">
                                <option value="09:00&ndash;18:00" selected="selected">09:00&ndash;18:00 (General Shift)</option>
                                <option value="10:00&ndash;19:00">10:00&ndash;19:00 (Sales Shift)</option>
                                <option value="07:00&ndash;15:00">07:00&ndash;15:00 (Early Shift)</option>
                                <option value="15:00&ndash;23:00">15:00&ndash;23:00 (Evening Shift)</option>
                                <option value="09:30&ndash;18:30">09:30&ndash;18:30 (Finance Shift)</option>
                            </select>
                        </div>
                    </div>

                    <!-- Row 3: Date Joined & Attendance Status -->
                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpJoined">Date Joined *</label>
                            <input type="date" id="txtEditEmpJoined" class="form-control" value="2019-03-15" required />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlEditEmpAttendance">Attendance Status *</label>
                            <select id="ddlEditEmpAttendance" class="form-control">
                                <option value="Present" selected="selected">Present</option>
                                <option value="On Leave">On Leave</option>
                                <option value="Absent">Absent</option>
                            </select>
                        </div>
                    </div>

                    <!-- Workshop Details Section -->
                    <div class="workshop-section">
                        <div class="workshop-label">WORKSHOP &amp; CLEARANCE DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtEditEmpWorkshop">Assigned Workshop / Section</label>
                                <input type="text" id="txtEditEmpWorkshop" class="form-control" value="Vault &amp; Casting Floor A" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditEmpStation">Station / Bench ID</label>
                                <input type="text" id="txtEditEmpStation" class="form-control" value="FLR-MGR-01" />
                            </div>
                        </div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtEditEmpSupervisor">Supervisor / Reporting Mentor</label>
                                <input type="text" id="txtEditEmpSupervisor" class="form-control" value="Operations Director" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="ddlEditEmpClearance">Access Clearance Level</label>
                                <select id="ddlEditEmpClearance" class="form-control">
                                    <option value="Level 1">Level 1 &mdash; General Facilities Access</option>
                                    <option value="Level 2">Level 2 &mdash; Quality Lab &amp; Workshop Floor</option>
                                    <option value="Level 3" selected="selected">Level 3 &mdash; Unrestricted High-Value Vault Access</option>
                                </select>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpNotes">Security &amp; Handling Notes</label>
                            <input type="text" id="txtEditEmpNotes" class="form-control" value="Shift lead for daily opening and vault weigh-ins. Certified dual-custody keyholder." />
                        </div>
                    </div>
                </div>

                <!-- Modal Footer -->
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary" onclick="alert('Employee profile updated successfully.');" data-bs-dismiss="modal">
                        Update Employee
                    </button>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
