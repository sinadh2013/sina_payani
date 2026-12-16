<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="siteSettingsAdmin.aspx.cs" Inherits="admin_siteSettingsAdmin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .page-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.07);
            padding: 25px;
            margin: 25px 15px;
            max-width: 750px;
        }
        .page-card h3 {
            margin: 0 0 20px;
            color: #222;
            font-weight: 700;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }
        .settings-section {
            margin-bottom: 28px;
        }
        .settings-section h4 {
            font-size: 15px;
            font-weight: 700;
            color: #222;
            background-color: #fffbea;
            border-right: 3px solid #D4AF37;
            padding: 8px 14px;
            margin-bottom: 16px;
            border-radius: 6px;
        }
        .form-group-row {
            margin-bottom: 14px;
        }
        .form-group-row label {
            display: block;
            font-size: 13px;
            font-weight: 600;
            color: #555;
            margin-bottom: 6px;
        }
        .form-group-row input[type="text"],
        .form-group-row textarea {
            width: 100%;
            padding: 9px 12px;
            border: 1px solid #ddd;
            border-radius: 8px;
            font-family: inherit;
            font-size: 13.5px;
            box-sizing: border-box;
        }
        .form-group-row textarea {
            min-height: 70px;
            resize: vertical;
        }
        .form-hint {
            font-size: 11px;
            color: #999;
            margin-top: 4px;
            display: block;
        }
        .btn-save-settings {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 700 !important;
            padding: 10px 30px !important;
            border-radius: 25px !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.15);
        }
        .btn-save-settings:hover { background-color: #222 !important; color: #D4AF37 !important; }
        .msg-box { padding: 10px 15px; border-radius: 8px; font-size: 13px; font-weight: 600; margin-bottom: 18px; }
        .msg-success { background-color: #e6f7ec; color: #28a745; }
        .msg-error { background-color: #fdecea; color: #d9534f; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <h3>ویرایش هدر و فوتر سایت</h3>

            <asp:Label ID="LabelMsg" runat="server" CssClass="msg-box" Visible="false"></asp:Label>

            <div class="settings-section">
                <h4>هدر (بالای سایت)</h4>
                <div class="form-group-row">
                    <label>متن نوار بالا</label>
                    <asp:TextBox ID="TextBoxTopBarText" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
                <div class="form-group-row">
                    <label>نام برند (لوگوی متنی کنار sina.dh)</label>
                    <asp:TextBox ID="TextBoxBrandText" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
            </div>

            <div class="settings-section">
                <h4>فوتر - ستون اول</h4>
                <div class="form-group-row">
                    <label>عنوان</label>
                    <asp:TextBox ID="TextBoxFooterCol1Title" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
                <div class="form-group-row">
                    <label>متن</label>
                    <asp:TextBox ID="TextBoxFooterCol1Text" runat="server" TextMode="MultiLine" CssClass="form-control"></asp:TextBox>
                </div>
            </div>

            <div class="settings-section">
                <h4>فوتر - ستون دوم</h4>
                <div class="form-group-row">
                    <label>عنوان</label>
                    <asp:TextBox ID="TextBoxFooterCol2Title" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
                <div class="form-group-row">
                    <label>لینک‌ها</label>
                    <asp:TextBox ID="TextBoxFooterCol2Links" runat="server" CssClass="form-control"></asp:TextBox>
                    <span class="form-hint">لینک‌ها رو با " | " از هم جدا کن. مثال: درباره ما | تماس با ما | قوانین</span>
                </div>
            </div>

            <div class="settings-section">
                <h4>فوتر - ستون سوم</h4>
                <div class="form-group-row">
                    <label>عنوان</label>
                    <asp:TextBox ID="TextBoxFooterCol3Title" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
                <div class="form-group-row">
                    <label>شماره تلفن</label>
                    <asp:TextBox ID="TextBoxFooterCol3Phone" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
            </div>

            <div class="settings-section">
                <h4>خط پایین فوتر</h4>
                <div class="form-group-row">
                    <label>متن</label>
                    <asp:TextBox ID="TextBoxFooterBottomText" runat="server" CssClass="form-control"></asp:TextBox>
                </div>
            </div>

            <asp:Button ID="ButtonSave" runat="server" CssClass="btn btn-save-settings" Text="ذخیره تغییرات" OnClick="ButtonSave_Click" />
        </div>
    </div>
</asp:Content>