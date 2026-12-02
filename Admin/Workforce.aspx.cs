using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using merchandise.Data;

namespace merchandise.Admin
{
    /// <summary>
    /// Workforce: Code-behind class for the SilverCore Human Resources &amp; Facility Workforce module.
    /// Backed by SilverCoreDB (tbl_Employees) with live department tallies, attendance KPIs,
    /// and pure ASP.NET validated Add &amp; Edit Employee workflows.
    /// </summary>
    public partial class Workforce : Page
    {
        public List<EmployeeDto> StaffRoster { get; private set; } = new List<EmployeeDto>();
        public int TotalStaff { get; private set; }
        public int PresentToday { get; private set; }
        public int OnLeave { get; private set; }
        public int Absent { get; private set; }
        public Dictionary<string, int> DepartmentBreakdown { get; private set; } = new Dictionary<string, int>();
        public string EmployeesJson { get; private set; } = "{}";

        // Add Employee Modal Controls (ValidationGroup="AddEmpGroup")
        protected TextBox txtAddEmpName;
        protected TextBox txtAddEmpRole;
        protected DropDownList ddlAddEmpDept;
        protected TextBox txtAddEmpPhone;
        protected DropDownList ddlAddEmpShift;
        protected TextBox txtAddEmpJoined;
        protected DropDownList ddlAddEmpAttendance;
        protected TextBox txtAddEmpWorkshop;
        protected TextBox txtAddEmpStation;
        protected TextBox txtAddEmpSupervisor;
        protected DropDownList ddlAddEmpClearance;
        protected TextBox txtAddEmpNotes;
        protected Button btnAddEmp;

        // Edit Employee Modal Controls (ValidationGroup="EditEmpGroup")
        protected HiddenField hfEditEmpCode;
        protected TextBox txtEditEmpName;
        protected TextBox txtEditEmpRole;
        protected DropDownList ddlEditEmpDept;
        protected TextBox txtEditEmpPhone;
        protected DropDownList ddlEditEmpShift;
        protected TextBox txtEditEmpJoined;
        protected DropDownList ddlEditEmpAttendance;
        protected TextBox txtEditEmpWorkshop;
        protected TextBox txtEditEmpStation;
        protected TextBox txtEditEmpSupervisor;
        protected DropDownList ddlEditEmpClearance;
        protected TextBox txtEditEmpNotes;
        protected Button btnUpdateEmp;

        protected void Page_Load(object sender, EventArgs e)
        {
            ConfigureMasterPageChrome();
            BindStaffData();
        }

        private void ConfigureMasterPageChrome()
        {
            if (Master is AdminMaster adminMaster)
            {
                adminMaster.PageTitle = "Workforce Management";
                adminMaster.PageSubtitle = "Track staff deployment, shift allocations, security clearances, and daily attendance logs across workshops and vaults.";
            }
        }

        private void BindStaffData()
        {
            StaffRoster = SilverCoreRepository.GetEmployees();
            TotalStaff = StaffRoster.Count;
            PresentToday = StaffRoster.Count(e => e.AttendanceStatus == "Present");
            OnLeave = StaffRoster.Count(e => e.AttendanceStatus == "On Leave");
            Absent = StaffRoster.Count(e => e.AttendanceStatus == "Absent");

            DepartmentBreakdown = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
            foreach (string dept in new[] { "Operations", "Quality", "Sales", "Security", "Finance", "Technology" })
            {
                DepartmentBreakdown[dept] = StaffRoster.Count(e => e.Department.Equals(dept, StringComparison.OrdinalIgnoreCase));
            }

            var map = StaffRoster.ToDictionary(
                emp => emp.EmployeeCode,
                emp => new
                {
                    code = emp.EmployeeCode,
                    name = emp.FullName,
                    role = emp.Role,
                    dept = emp.Department,
                    phone = emp.Phone,
                    shift = emp.ShiftTiming,
                    joined = emp.DateJoined.ToString("yyyy-MM-dd"),
                    attendance = emp.AttendanceStatus,
                    workshop = emp.WorkshopAssignment,
                    station = emp.StationId,
                    supervisor = emp.Supervisor,
                    clearance = emp.ClearanceLevel,
                    notes = emp.Notes
                });

            EmployeesJson = new JavaScriptSerializer().Serialize(map);
        }

        protected int GetDeptCount(string dept)
        {
            return DepartmentBreakdown.TryGetValue(dept, out int c) ? c : 0;
        }

        protected string GetAttendanceBadgeClass(string status)
        {
            switch (status)
            {
                case "Present": return "badge-success";
                case "On Leave": return "badge-warning";
                case "Absent": return "badge-danger";
                default: return "badge-secondary";
            }
        }

        protected void btnAddEmp_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string fullName = (txtAddEmpName?.Text ?? string.Empty).Trim();
            string role = (txtAddEmpRole?.Text ?? string.Empty).Trim();
            string dept = ddlAddEmpDept?.SelectedValue ?? "Operations";
            string phone = (txtAddEmpPhone?.Text ?? string.Empty).Trim();
            string shift = ddlAddEmpShift?.SelectedValue ?? "09:00-18:00";
            DateTime.TryParse(txtAddEmpJoined?.Text, out DateTime joined);
            if (joined == DateTime.MinValue) joined = DateTime.Today;
            string attendance = ddlAddEmpAttendance?.SelectedValue ?? "Present";

            SilverCoreRepository.AddEmployee(
                fullName, role, dept, phone, shift, joined, attendance,
                txtAddEmpWorkshop?.Text?.Trim(),
                txtAddEmpStation?.Text?.Trim(),
                txtAddEmpSupervisor?.Text?.Trim(),
                ddlAddEmpClearance?.SelectedValue ?? "Level 1",
                txtAddEmpNotes?.Text?.Trim());

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }

        protected void btnUpdateEmp_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
                return;

            string code = (hfEditEmpCode?.Value ?? string.Empty).Trim();
            if (string.IsNullOrEmpty(code)) return;

            string fullName = (txtEditEmpName?.Text ?? string.Empty).Trim();
            string role = (txtEditEmpRole?.Text ?? string.Empty).Trim();
            string dept = ddlEditEmpDept?.SelectedValue ?? "Operations";
            string phone = (txtEditEmpPhone?.Text ?? string.Empty).Trim();
            string shift = ddlEditEmpShift?.SelectedValue ?? "09:00-18:00";
            DateTime.TryParse(txtEditEmpJoined?.Text, out DateTime joined);
            if (joined == DateTime.MinValue) joined = DateTime.Today;
            string attendance = ddlEditEmpAttendance?.SelectedValue ?? "Present";

            SilverCoreRepository.UpdateEmployee(
                code, fullName, role, dept, phone, shift, joined, attendance,
                txtEditEmpWorkshop?.Text?.Trim(),
                txtEditEmpStation?.Text?.Trim(),
                txtEditEmpSupervisor?.Text?.Trim(),
                ddlEditEmpClearance?.SelectedValue ?? "Level 1",
                txtEditEmpNotes?.Text?.Trim());

            Response.Redirect(Request.RawUrl, false);
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}
