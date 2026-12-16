<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="profile.aspx.cs" Inherits="uzersSina_profile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .profile-page-card {
            max-width: 750px;
            margin: 0 auto;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 6px 24px rgba(0,0,0,0.08);
            padding: 35px;
        }
        .profile-page-card h2 {
            color: var(--text-dark);
            font-weight: 800;
            font-size: 24px;
            margin-bottom: 8px;
        }
        .profile-page-card .subtitle {
            color: var(--text-muted);
            font-size: 13.5px;
            margin-bottom: 25px;
            padding-bottom: 20px;
            border-bottom: 2px solid #f5f5f5;
        }
        .profile-section-title {
            font-weight: 700;
            font-size: 15px;
            color: var(--main-color);
            margin: 25px 0 15px;
        }
        .profile-row {
            margin-bottom: 16px;
        }
        .profile-row label {
            display: block;
            font-size: 13.5px;
            font-weight: 600;
            color: var(--text-dark);
            margin-bottom: 6px;
        }
        .profile-input {
            width: 100%;
            padding: 10px 14px !important;
            border: 1px solid #ddd !important;
            border-radius: 8px !important;
            transition: border-color 0.2s;
        }
        .profile-input:focus {
            border-color: var(--main-color) !important;
            outline: none !important;
        }
        .profile-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 0 20px;
        }
        @media (max-width: 600px) {
            .profile-grid { grid-template-columns: 1fr; }
        }
        .validator-style {
            color: #d9534f !important;
            font-size: 12px !important;
            display: block;
            margin-top: 4px;
        }
        .alert-style {
            display: block;
            margin-bottom: 18px;
            padding: 12px 16px;
            border-radius: 8px;
            font-size: 13.5px;
            font-weight: 600;
        }
        .alert-success { background-color: #e6f7ec; color: #28a745; }
        .alert-error { background-color: #fdecea; color: #d9534f; }
        .btn-save-profile {
            margin-top: 15px;
        }
        .readonly-username {
            background-color: #f7f7f7 !important;
            color: var(--text-muted) !important;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="profile-page-card">
            <h2>پروفایل من</h2>
            <div class="subtitle">برای ثبت سفارش، این اطلاعات باید تکمیل بشه.</div>

            <asp:Label ID="LabelAlert" runat="server" CssClass="alert-style" Visible="false"></asp:Label>

            <div class="profile-row">
                <label>نام کاربری</label>
                <asp:TextBox ID="TextBoxUsername" runat="server" CssClass="form-control profile-input readonly-username" ReadOnly="true"></asp:TextBox>
            </div>

            <div class="profile-section-title">اطلاعات هویتی</div>
            <div class="profile-grid">
                <div class="profile-row">
                    <label>نام *</label>
                    <asp:TextBox ID="TextBoxFirstName" runat="server" CssClass="form-control profile-input"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="TextBoxFirstName"
                        CssClass="validator-style" ErrorMessage="نام را وارد کنید" Display="Dynamic" ValidationGroup="ProfileForm" />
                </div>
                <div class="profile-row">
                    <label>نام خانوادگی *</label>
                    <asp:TextBox ID="TextBoxLastName" runat="server" CssClass="form-control profile-input"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="TextBoxLastName"
                        CssClass="validator-style" ErrorMessage="نام خانوادگی را وارد کنید" Display="Dynamic" ValidationGroup="ProfileForm" />
                </div>
                <div class="profile-row">
                    <label>نام پدر *</label>
                    <asp:TextBox ID="TextBoxFatherName" runat="server" CssClass="form-control profile-input"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="TextBoxFatherName"
                        CssClass="validator-style" ErrorMessage="نام پدر را وارد کنید" Display="Dynamic" ValidationGroup="ProfileForm" />
                </div>
                <div class="profile-row">
                    <label>کد ملی *</label>
                    <asp:TextBox ID="TextBoxNationalCode" runat="server" CssClass="form-control profile-input" MaxLength="10"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="TextBoxNationalCode"
                        CssClass="validator-style" ErrorMessage="کد ملی را وارد کنید" Display="Dynamic" ValidationGroup="ProfileForm" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="TextBoxNationalCode"
                        CssClass="validator-style" ErrorMessage="کد ملی باید ۱۰ رقم باشد" ValidationExpression="\d{10}"
                        Display="Dynamic" ValidationGroup="ProfileForm" />
                </div>
            </div>

            <div class="profile-section-title">اطلاعات تماس</div>
            <div class="profile-grid">
                <div class="profile-row">
                    <label>شماره موبایل *</label>
                    <asp:TextBox ID="TextBoxMobilePhone" runat="server" CssClass="form-control profile-input" MaxLength="11"></asp:TextBox>
                    <asp:RequiredFieldValidator runat="server" ControlToValidate="TextBoxMobilePhone"
                        CssClass="validator-style" ErrorMessage="شماره موبایل را وارد کنید" Display="Dynamic" ValidationGroup="ProfileForm" />
                    <asp:RegularExpressionValidator runat="server" ControlToValidate="TextBoxMobilePhone"
                        CssClass="validator-style" ErrorMessage="فرمت موبایل صحیح نیست (مثال: 09123456789)" ValidationExpression="09\d{9}"
                        Display="Dynamic" ValidationGroup="ProfileForm" />
                </div>
                <div class="profile-row">
                    <label>شماره تلفن منزل</label>
                    <asp:TextBox ID="TextBoxHomePhone" runat="server" CssClass="form-control profile-input" MaxLength="15"></asp:TextBox>
                </div>
            </div>

            <div class="profile-row" style="margin-top:20px; padding-top:16px; border-top:2px solid #f5f5f5;">
                <span style="font-size:13px; color:var(--text-muted);">
                    آدرس‌های ارسال حالا از صفحه‌ی
                    <a href="~/uzersSina/addresses.aspx" runat="server" style="color:var(--main-color); font-weight:700;">«مکان‌های من»</a>
                    مدیریت می‌شن.
                </span>
            </div>

            <%-- فیلدهای دلخواهی که ادمین اضافه کرده --%>
            <asp:PlaceHolder ID="PlaceHolderCustomTitle" runat="server" Visible="false">
                <div class="profile-section-title">اطلاعات تکمیلی</div>
            </asp:PlaceHolder>
            <asp:Repeater ID="RepeaterCustomFields" runat="server" OnItemDataBound="RepeaterCustomFields_ItemDataBound">
                <ItemTemplate>
                    <div class="profile-row">
                        <asp:HiddenField ID="HiddenFieldId" runat="server" Value='<%# Eval("FieldId") %>' />
                        <asp:HiddenField ID="HiddenFieldRequired" runat="server" Value='<%# Eval("IsRequired") %>' />
                        <asp:HiddenField ID="HiddenFieldLabel" runat="server" Value='<%# Eval("FieldLabel") %>' />
                        <label>
                            <%# Eval("FieldLabel") %>
                            <%# Convert.ToBoolean(Eval("IsRequired")) ? " *" : " (اختیاری)" %>
                        </label>
                        <asp:TextBox ID="TextBoxCustomValue" runat="server" CssClass="form-control profile-input"></asp:TextBox>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <asp:Button ID="ButtonSaveProfile" runat="server" CssClass="btn btn-user-primary btn-save-profile"
                Text="ذخیره‌ی اطلاعات" OnClick="ButtonSaveProfile_Click" ValidationGroup="ProfileForm" />
        </div>
    </div>
</asp:Content>