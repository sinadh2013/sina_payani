<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="loginWithMobile.aspx.cs" Inherits="uzersSina_loginWithMobile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .otp-wrapper {
            max-width: 420px;
            margin: 30px auto 60px;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 6px 24px rgba(0,0,0,0.08);
            padding: 40px;
        }
        .otp-wrapper h3 {
            margin: 0 0 10px;
            color: var(--text-dark);
            font-weight: 800;
            text-align: center;
        }
        .otp-wrapper p.sub {
            text-align: center;
            color: var(--text-muted);
            font-size: 13.5px;
            margin-bottom: 25px;
        }
        .otp-wrapper input[type="text"] {
            width: 100%;
            padding: 12px 14px;
            border: 1px solid #ddd;
            border-radius: 10px;
            font-size: 15px;
            margin-bottom: 15px;
            text-align: center;
            direction: ltr;
        }
        .otp-wrapper input[type="text"]:focus {
            border-color: var(--main-color);
            outline: none;
        }
        .msg-box {
            padding: 10px 15px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 15px;
            text-align: center;
        }
        .msg-success { background-color: #e6f7ec; color: #28a745; }
        .msg-error { background-color: #fdecea; color: #d9534f; }
        .otp-wrapper .btn-user-primary { width: 100%; text-align: center; }
        .resend-link { text-align: center; margin-top: 15px; font-size: 12.5px; }
        .resend-link a { color: var(--main-color); cursor: pointer; text-decoration: none; font-weight: 600; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="otp-wrapper">
            <h3>ورود با شماره موبایل</h3>
            <p class="sub">کد یکبار مصرف برای شماره‌ات پیامک می‌شه</p>

            <asp:Label ID="LabelMsg" runat="server" CssClass="msg-box" Visible="false"></asp:Label>

            <!-- مرحله ۱: وارد کردن شماره موبایل -->
            <asp:Panel ID="PanelStep1" runat="server">
                <asp:TextBox ID="TextBoxMobile" runat="server" placeholder="09xxxxxxxxx" MaxLength="11"></asp:TextBox>
                <asp:Button ID="ButtonSendCode" runat="server" CssClass="btn-user-primary" Text="ارسال کد" OnClick="ButtonSendCode_Click" />
            </asp:Panel>

            <!-- مرحله ۲: وارد کردن کد تایید -->
            <asp:Panel ID="PanelStep2" runat="server" Visible="false">
                <asp:TextBox ID="TextBoxCode" runat="server" placeholder="کد ۵ رقمی" MaxLength="5"></asp:TextBox>
                <asp:Button ID="ButtonVerifyCode" runat="server" CssClass="btn-user-primary" Text="تایید و ورود" OnClick="ButtonVerifyCode_Click" />
                <div class="resend-link">
                    <asp:LinkButton ID="LinkButtonResend" runat="server" OnClick="LinkButtonResend_Click">ارسال مجدد کد</asp:LinkButton>
                </div>
            </asp:Panel>

            <asp:HiddenField ID="HiddenFieldMobile" runat="server" />
        </div>
    </div>
</asp:Content>