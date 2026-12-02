<%@ Page Title="Workforce Management | SilverCore" Language="C#" MasterPageFile="~/Admin/AdminMaster.Master" AutoEventWireup="true" CodeBehind="Workforce.aspx.cs" Inherits="merchandise.Admin.Workforce" %>

<%--
    VALIDATION STRATEGY &mdash; Workforce.aspx
    All form validation uses ASP.NET server-side controls ONLY (RequiredFieldValidator,
    RegularExpressionValidator, ValidationSummary, asp:Button).
    Zero HTML5 'required' attributes.
--%>

<asp:Content ID="HeadContentWork" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .field-validator { display: block; font-size: 11.5px; color: #dc3545; margin-top: 4px; font-weight: 500; }
        .validation-summary-errors { background: #fff3cd; border: 1px solid #ffc107; border-radius: 6px; padding: 10px 14px; margin-bottom: 14px; font-size: 12.5px; color: #856404; }
        .validation-summary-errors ul { margin: 0; padding-left: 16px; }
    </style>
</asp:Content>

<asp:Content ID="ContentWorkforce" ContentPlaceHolderID="MainContent" runat="server">
    <!-- SECTION: KPI SUMMARY METRIC CARDS -->
    <div class="stats-row">
        <div class="stat-card blue">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg></div>
            <div class="stat-label">TOTAL STAFF</div>
            <div class="stat-value blue"><%= TotalStaff %></div>
            <div class="stat-sub">Active payroll headcount</div>
        </div>

        <div class="stat-card green">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg></div>
            <div class="stat-label">PRESENT TODAY</div>
            <div class="stat-value green"><%= PresentToday %></div>
            <div class="stat-sub"><%= TotalStaff > 0 ? Math.Round(PresentToday * 100.0 / TotalStaff, 0) : 0 %>% on-duty operational strength</div>
        </div>

        <div class="stat-card orange">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/><line x1="8" y1="14" x2="16" y2="14"/></svg></div>
            <div class="stat-label">ON LEAVE</div>
            <div class="stat-value orange"><%= OnLeave %></div>
            <div class="stat-sub">Approved annual / sick leave</div>
        </div>

        <div class="stat-card red">
            <div class="stat-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z"/><line x1="12" y1="9" x2="12" y2="13"/><line x1="12" y1="17" x2="12.01" y2="17"/></svg></div>
            <div class="stat-label">ABSENT</div>
            <div class="stat-value red"><%= Absent %></div>
            <div class="stat-sub">Requires supervisor review</div>
        </div>
    </div>

    <!-- SECTION: DATA TABLE CONTAINER & CONTROLS -->
    <div class="data-table-wrap">
        <div class="dept-tabs">
            <button type="button" class="dept-tab active" data-dept="all">All <span class="count"><%= TotalStaff %></span></button>
            <button type="button" class="dept-tab" data-dept="Operations">Operations <span class="count"><%= GetDeptCount("Operations") %></span></button>
            <button type="button" class="dept-tab" data-dept="Quality">Quality <span class="count"><%= GetDeptCount("Quality") %></span></button>
            <button type="button" class="dept-tab" data-dept="Sales">Sales <span class="count"><%= GetDeptCount("Sales") %></span></button>
            <button type="button" class="dept-tab" data-dept="Security">Security <span class="count"><%= GetDeptCount("Security") %></span></button>
            <button type="button" class="dept-tab" data-dept="Finance">Finance <span class="count"><%= GetDeptCount("Finance") %></span></button>
            <button type="button" class="dept-tab" data-dept="Technology">Technology <span class="count"><%= GetDeptCount("Technology") %></span></button>
        </div>

        <div class="table-toolbar">
            <div class="search-input-wrap" style="width: 320px;">
                <span class="search-icon"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg></span>
                <input type="text" id="emp-search" placeholder="Search employee name, role, ID, phone..." />
            </div>

            <div style="display: flex; gap: 10px; align-items: center;">
                <select id="ddlToolbarDept" class="form-control" style="width: 170px;" onchange="var tab = document.querySelector('.dept-tab[data-dept=\'' + this.value + '\']'); if(tab) tab.click();">
                    <option value="all">All Departments</option>
                    <option value="Operations">Operations (<%= GetDeptCount("Operations") %>)</option>
                    <option value="Quality">Quality (<%= GetDeptCount("Quality") %>)</option>
                    <option value="Sales">Sales (<%= GetDeptCount("Sales") %>)</option>
                    <option value="Security">Security (<%= GetDeptCount("Security") %>)</option>
                    <option value="Finance">Finance (<%= GetDeptCount("Finance") %>)</option>
                    <option value="Technology">Technology (<%= GetDeptCount("Technology") %>)</option>
                </select>

                <button type="button" class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addEmpModal">
                    <span style="font-size: 16px; line-height: 1;">+</span> Add Employee
                </button>
            </div>
        </div>

        <div class="date-filter-row">
            <span class="filter-label">Attendance Shift Filter:</span>
            <select id="ddlShiftFilter" class="form-control" style="width: 170px;" onchange="filterWorkforceExtra()">
                <option value="all">All Shifts</option>
                <option value="07:00-15:00">07:00-15:00</option>
                <option value="09:00-18:00">09:00-18:00</option>
                <option value="09:30-18:30">09:30-18:30</option>
                <option value="10:00-19:00">10:00-19:00</option>
                <option value="15:00-23:00">15:00-23:00</option>
            </select>
            <select id="ddlAttFilter" class="form-control" style="width: 150px;" onchange="filterWorkforceExtra()">
                <option value="all">All Attendance</option>
                <option value="Present">Present</option>
                <option value="On Leave">On Leave</option>
                <option value="Absent">Absent</option>
            </select>
            <button type="button" class="btn btn-icon btn-sm" onclick="resetWorkforceFilters()" title="Reset filters">&#8634; Reset</button>
        </div>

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
                <% foreach (var emp in StaffRoster) { %>
                <tr class="emp-row" data-dept="<%= Server.HtmlEncode(emp.Department) %>" data-shift="<%= Server.HtmlEncode(emp.ShiftTiming) %>" data-att="<%= Server.HtmlEncode(emp.AttendanceStatus) %>">
                    <td>
                        <div class="avatar-cell">
                            <div class="avatar-init <%= Server.HtmlEncode(emp.AvatarColorClass) %>"><%= Server.HtmlEncode(emp.AvatarInitials) %></div>
                            <div>
                                <div class="cell-primary"><%= Server.HtmlEncode(emp.FullName) %></div>
                                <div class="cell-secondary"><%= Server.HtmlEncode(emp.EmployeeCode) %></div>
                            </div>
                        </div>
                    </td>
                    <td><%= Server.HtmlEncode(emp.Role) %></td>
                    <td><span class="dept-<%= Server.HtmlEncode(emp.Department.ToLowerInvariant()) %>"><%= Server.HtmlEncode(emp.Department) %></span></td>
                    <td><%= Server.HtmlEncode(emp.ShiftTiming) %></td>
                    <td><%= Server.HtmlEncode(emp.Phone) %></td>
                    <td><%= emp.DateJoined.ToString("yyyy-MM-dd") %></td>
                    <td><span class="badge <%= GetAttendanceBadgeClass(emp.AttendanceStatus) %>"><%= Server.HtmlEncode(emp.AttendanceStatus) %></span></td>
                    <td style="text-align: right;">
                        <button type="button" class="btn btn-secondary btn-sm" onclick="openEditEmployeeModal('<%= Server.HtmlEncode(emp.EmployeeCode) %>')">
                            Edit
                        </button>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>

        <div class="table-footer" id="emp-table-footer">
            Showing <%= StaffRoster.Count %> of <%= StaffRoster.Count %> employees
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 1: ADD EMPLOYEE MODAL (Pure .NET Validation)                         -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="addEmpModal" tabindex="-1" aria-labelledby="addEmpModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="addEmpModalLabel">Add New Employee Profile</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:ValidationSummary ID="vsAddEmp" runat="server"
                        ValidationGroup="AddEmpGroup" ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList" HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpName">Full Name *</label>
                            <asp:TextBox ID="txtAddEmpName" runat="server" CssClass="form-control" placeholder="e.g. Vikram Malhotra" />
                            <asp:RequiredFieldValidator ID="rfvAddEmpName" runat="server"
                                ControlToValidate="txtAddEmpName" ValidationGroup="AddEmpGroup"
                                ErrorMessage="Employee Full Name is required." Text="&#9888; Full Name is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpRole">Role / Designation *</label>
                            <asp:TextBox ID="txtAddEmpRole" runat="server" CssClass="form-control" placeholder="e.g. Master Goldsmith / Appraiser" />
                            <asp:RequiredFieldValidator ID="rfvAddEmpRole" runat="server"
                                ControlToValidate="txtAddEmpRole" ValidationGroup="AddEmpGroup"
                                ErrorMessage="Role / Designation is required." Text="&#9888; Role is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="ddlAddEmpDept">Department *</label>
                            <asp:DropDownList ID="ddlAddEmpDept" runat="server" CssClass="form-control">
                                <asp:ListItem Value="Operations">Operations</asp:ListItem>
                                <asp:ListItem Value="Quality">Quality</asp:ListItem>
                                <asp:ListItem Value="Sales">Sales</asp:ListItem>
                                <asp:ListItem Value="Security">Security</asp:ListItem>
                                <asp:ListItem Value="Finance">Finance</asp:ListItem>
                                <asp:ListItem Value="Technology">Technology</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpPhone">Phone Number *</label>
                            <asp:TextBox ID="txtAddEmpPhone" runat="server" CssClass="form-control" placeholder="+91 98XXX XXXXX" />
                            <asp:RequiredFieldValidator ID="rfvAddEmpPhone" runat="server"
                                ControlToValidate="txtAddEmpPhone" ValidationGroup="AddEmpGroup"
                                ErrorMessage="Phone number is required." Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revAddEmpPhone" runat="server"
                                ControlToValidate="txtAddEmpPhone" ValidationGroup="AddEmpGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,25}$"
                                ErrorMessage="Enter a valid phone number." Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlAddEmpShift">Shift Timing *</label>
                            <asp:DropDownList ID="ddlAddEmpShift" runat="server" CssClass="form-control">
                                <asp:ListItem Value="09:00-18:00">09:00-18:00 (General Shift)</asp:ListItem>
                                <asp:ListItem Value="10:00-19:00">10:00-19:00 (Sales Shift)</asp:ListItem>
                                <asp:ListItem Value="07:00-15:00">07:00-15:00 (Early Shift)</asp:ListItem>
                                <asp:ListItem Value="15:00-23:00">15:00-23:00 (Evening Shift)</asp:ListItem>
                                <asp:ListItem Value="09:30-18:30">09:30-18:30 (Finance Shift)</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpJoined">Date Joined *</label>
                            <asp:TextBox ID="txtAddEmpJoined" runat="server" TextMode="Date" CssClass="form-control" Text="2026-10-18" />
                            <asp:RequiredFieldValidator ID="rfvAddEmpJoined" runat="server"
                                ControlToValidate="txtAddEmpJoined" ValidationGroup="AddEmpGroup"
                                ErrorMessage="Date Joined is required." Text="&#9888; Date Joined is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlAddEmpAttendance">Initial Attendance Status *</label>
                            <asp:DropDownList ID="ddlAddEmpAttendance" runat="server" CssClass="form-control">
                                <asp:ListItem Value="Present" Selected="True">Present</asp:ListItem>
                                <asp:ListItem Value="On Leave">On Leave</asp:ListItem>
                                <asp:ListItem Value="Absent">Absent</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="workshop-section">
                        <div class="workshop-label">WORKSHOP &amp; CLEARANCE DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtAddEmpWorkshop">Assigned Workshop / Section</label>
                                <asp:TextBox ID="txtAddEmpWorkshop" runat="server" CssClass="form-control" placeholder="e.g. Main Ingot Melting &amp; Assay Floor" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtAddEmpStation">Station / Bench ID</label>
                                <asp:TextBox ID="txtAddEmpStation" runat="server" CssClass="form-control" placeholder="e.g. BNCH-OP-03" />
                            </div>
                        </div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtAddEmpSupervisor">Supervisor / Reporting Mentor</label>
                                <asp:TextBox ID="txtAddEmpSupervisor" runat="server" CssClass="form-control" placeholder="e.g. Ramesh Nair (Floor Manager)" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="ddlAddEmpClearance">Access Clearance Level</label>
                                <asp:DropDownList ID="ddlAddEmpClearance" runat="server" CssClass="form-control">
                                    <asp:ListItem Value="Level 1">Level 1 &mdash; General Facilities Access</asp:ListItem>
                                    <asp:ListItem Value="Level 2">Level 2 &mdash; Quality Lab &amp; Workshop Floor</asp:ListItem>
                                    <asp:ListItem Value="Level 3">Level 3 &mdash; Unrestricted High-Value Vault Access</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtAddEmpNotes">Security &amp; Competency Notes</label>
                            <asp:TextBox ID="txtAddEmpNotes" runat="server" CssClass="form-control" placeholder="e.g. Certified for X-ray fluorescence spectrometry operation" />
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnAddEmp" runat="server"
                        Text="Add Employee" CssClass="btn btn-primary"
                        ValidationGroup="AddEmpGroup" CausesValidation="true"
                        OnClick="btnAddEmp_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- ========================================================================== -->
    <!-- MODAL 2: EDIT EMPLOYEE MODAL (Pure .NET Validation)                        -->
    <!-- ========================================================================== -->
    <div class="modal fade" id="editEmpModal" tabindex="-1" aria-labelledby="editEmpModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title" id="editEmpModalLabel">Edit Employee &mdash; <span id="edit-emp-title-lbl">EMP-001</span></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body">
                    <asp:HiddenField ID="hfEditEmpCode" runat="server" ClientIDMode="Static" />

                    <asp:ValidationSummary ID="vsEditEmp" runat="server"
                        ValidationGroup="EditEmpGroup" ShowSummary="true" ShowMessageBox="false"
                        DisplayMode="BulletList" HeaderText="Please fix the following errors:"
                        CssClass="validation-summary-errors" />

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpName">Full Name *</label>
                            <asp:TextBox ID="txtEditEmpName" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditEmpName" runat="server"
                                ControlToValidate="txtEditEmpName" ValidationGroup="EditEmpGroup"
                                ErrorMessage="Full Name is required." Text="&#9888; Full Name is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpRole">Role / Designation *</label>
                            <asp:TextBox ID="txtEditEmpRole" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditEmpRole" runat="server"
                                ControlToValidate="txtEditEmpRole" ValidationGroup="EditEmpGroup"
                                ErrorMessage="Role is required." Text="&#9888; Role is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                    </div>

                    <div class="form-row form-row-3">
                        <div class="form-group">
                            <label class="form-label" for="ddlEditEmpDept">Department *</label>
                            <asp:DropDownList ID="ddlEditEmpDept" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="Operations">Operations</asp:ListItem>
                                <asp:ListItem Value="Quality">Quality</asp:ListItem>
                                <asp:ListItem Value="Sales">Sales</asp:ListItem>
                                <asp:ListItem Value="Security">Security</asp:ListItem>
                                <asp:ListItem Value="Finance">Finance</asp:ListItem>
                                <asp:ListItem Value="Technology">Technology</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpPhone">Phone Number *</label>
                            <asp:TextBox ID="txtEditEmpPhone" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditEmpPhone" runat="server"
                                ControlToValidate="txtEditEmpPhone" ValidationGroup="EditEmpGroup"
                                ErrorMessage="Phone is required." Text="&#9888; Phone is required."
                                CssClass="field-validator" Display="Dynamic" />
                            <asp:RegularExpressionValidator ID="revEditEmpPhone" runat="server"
                                ControlToValidate="txtEditEmpPhone" ValidationGroup="EditEmpGroup"
                                ValidationExpression="^[+]?[0-9\s\-()]{7,25}$"
                                ErrorMessage="Enter a valid phone number." Text="&#9888; Enter a valid phone number."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlEditEmpShift">Shift Timing *</label>
                            <asp:DropDownList ID="ddlEditEmpShift" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="09:00-18:00">09:00-18:00 (General Shift)</asp:ListItem>
                                <asp:ListItem Value="10:00-19:00">10:00-19:00 (Sales Shift)</asp:ListItem>
                                <asp:ListItem Value="07:00-15:00">07:00-15:00 (Early Shift)</asp:ListItem>
                                <asp:ListItem Value="15:00-23:00">15:00-23:00 (Evening Shift)</asp:ListItem>
                                <asp:ListItem Value="09:30-18:30">09:30-18:30 (Finance Shift)</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="form-row form-row-2">
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpJoined">Date Joined *</label>
                            <asp:TextBox ID="txtEditEmpJoined" runat="server" ClientIDMode="Static" TextMode="Date" CssClass="form-control" />
                            <asp:RequiredFieldValidator ID="rfvEditEmpJoined" runat="server"
                                ControlToValidate="txtEditEmpJoined" ValidationGroup="EditEmpGroup"
                                ErrorMessage="Date Joined is required." Text="&#9888; Date Joined is required."
                                CssClass="field-validator" Display="Dynamic" />
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="ddlEditEmpAttendance">Attendance Status *</label>
                            <asp:DropDownList ID="ddlEditEmpAttendance" runat="server" ClientIDMode="Static" CssClass="form-control">
                                <asp:ListItem Value="Present">Present</asp:ListItem>
                                <asp:ListItem Value="On Leave">On Leave</asp:ListItem>
                                <asp:ListItem Value="Absent">Absent</asp:ListItem>
                            </asp:DropDownList>
                        </div>
                    </div>

                    <div class="workshop-section">
                        <div class="workshop-label">WORKSHOP &amp; CLEARANCE DETAILS</div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtEditEmpWorkshop">Assigned Workshop / Section</label>
                                <asp:TextBox ID="txtEditEmpWorkshop" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="txtEditEmpStation">Station / Bench ID</label>
                                <asp:TextBox ID="txtEditEmpStation" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                        </div>
                        <div class="form-row form-row-2">
                            <div class="form-group">
                                <label class="form-label" for="txtEditEmpSupervisor">Supervisor / Reporting Mentor</label>
                                <asp:TextBox ID="txtEditEmpSupervisor" runat="server" ClientIDMode="Static" CssClass="form-control" />
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="ddlEditEmpClearance">Access Clearance Level</label>
                                <asp:DropDownList ID="ddlEditEmpClearance" runat="server" ClientIDMode="Static" CssClass="form-control">
                                    <asp:ListItem Value="Level 1">Level 1 &mdash; General Facilities Access</asp:ListItem>
                                    <asp:ListItem Value="Level 2">Level 2 &mdash; Quality Lab &amp; Workshop Floor</asp:ListItem>
                                    <asp:ListItem Value="Level 3">Level 3 &mdash; Unrestricted High-Value Vault Access</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="txtEditEmpNotes">Security &amp; Handling Notes</label>
                            <asp:TextBox ID="txtEditEmpNotes" runat="server" ClientIDMode="Static" CssClass="form-control" />
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnUpdateEmp" runat="server"
                        Text="Update Employee" CssClass="btn btn-primary"
                        ValidationGroup="EditEmpGroup" CausesValidation="true"
                        OnClick="btnUpdateEmp_Click" />
                </div>
            </div>
        </div>
    </div>

    <script>
        const EMPLOYEES_DATA = <%= EmployeesJson %>;

        function openEditEmployeeModal(code) {
            const e = EMPLOYEES_DATA[code];
            if (!e) return;

            document.getElementById('hfEditEmpCode').value = e.code;
            document.getElementById('edit-emp-title-lbl').textContent = e.name + ' (' + e.code + ')';
            document.getElementById('txtEditEmpName').value = e.name;
            document.getElementById('txtEditEmpRole').value = e.role;
            document.getElementById('ddlEditEmpDept').value = e.dept;
            document.getElementById('txtEditEmpPhone').value = e.phone;
            document.getElementById('ddlEditEmpShift').value = e.shift;
            document.getElementById('txtEditEmpJoined').value = e.joined;
            document.getElementById('ddlEditEmpAttendance').value = e.attendance;
            document.getElementById('txtEditEmpWorkshop').value = e.workshop || '';
            document.getElementById('txtEditEmpStation').value = e.station || '';
            document.getElementById('txtEditEmpSupervisor').value = e.supervisor || '';
            document.getElementById('txtEditEmpNotes').value = e.notes || '';

            const clr = (e.clearance || 'Level 1').startsWith('Level 3') ? 'Level 3' :
                        (e.clearance || '').startsWith('Level 2') ? 'Level 2' : 'Level 1';
            document.getElementById('ddlEditEmpClearance').value = clr;

            bootstrap.Modal.getOrCreateInstance(document.getElementById('editEmpModal')).show();
        }

        function filterWorkforceExtra() {
            const shift = document.getElementById('ddlShiftFilter').value;
            const att = document.getElementById('ddlAttFilter').value;
            let count = 0;
            document.querySelectorAll('#workforce-table tbody tr').forEach(function (row) {
                const s = row.getAttribute('data-shift') || '';
                const a = row.getAttribute('data-att') || '';
                const show = (shift === 'all' || s === shift) && (att === 'all' || a === att);
                row.style.display = show ? '' : 'none';
                if (show) count++;
            });
            document.getElementById('emp-table-footer').textContent = 'Showing ' + count + ' of <%= StaffRoster.Count %> employees';
        }

        function resetWorkforceFilters() {
            document.getElementById('emp-search').value = '';
            document.getElementById('ddlShiftFilter').value = 'all';
            document.getElementById('ddlAttFilter').value = 'all';
            document.getElementById('ddlToolbarDept').value = 'all';
            const allTab = document.querySelector('.dept-tab[data-dept="all"]');
            if (allTab) allTab.click();
            document.getElementById('emp-table-footer').textContent = 'Showing <%= StaffRoster.Count %> of <%= StaffRoster.Count %> employees';
        }
    </script>
</asp:Content>
