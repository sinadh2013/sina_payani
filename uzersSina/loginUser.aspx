<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="loginUser.aspx.cs" Inherits="uzersSina_loginUser" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .login-wrapper-user {
            display: flex;
            min-height: 480px;
            max-width: 900px;
            margin: 10px auto 40px;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 6px 28px rgba(0,0,0,0.09);
        }

        .login-brand-panel-user {
            flex: 1;
            background: linear-gradient(135deg, var(--main-color), var(--secondary-color));
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 40px;
            text-align: center;
        }
        .login-brand-panel-user h2 {
            color: #fff;
            font-weight: 800;
            font-size: 30px;
            margin-bottom: 15px;
        }
        .login-brand-panel-user p {
            color: rgba(255,255,255,0.85);
            font-size: 14px;
            max-width: 260px;
            line-height: 1.9;
        }

        .login-form-panel-user {
            flex: 1;
            background-color: #fff;
            display: flex;
            flex-direction: column;
            justify-content: center;
            padding: 45px;
        }
        .login-form-panel-user h3 {
            margin: 0 0 25px 0;
            color: var(--text-dark);
            font-weight: 700;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }

        .login-style-user table td {
            padding: 8px 5px !important;
        }
        .login-style-user input[type="text"],
        .login-style-user input[type="password"] {
            width: 100% !important;
            padding: 10px 14px !important;
            border: 1px solid #ddd !important;
            border-radius: 8px !important;
            transition: border-color 0.2s;
        }
        .login-style-user input[type="text"]:focus,
        .login-style-user input[type="password"]:focus {
            border-color: var(--main-color) !important;
            outline: none !important;
        }
        .login-style-user input[type="submit"] {
            background: linear-gradient(135deg, var(--main-color), var(--secondary-color)) !important;
            color: #fff !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 10px 28px !important;
            border-radius: 30px !important;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 10px;
        }
        .login-style-user input[type="submit"]:hover {
            opacity: 0.9;
            transform: translateY(-2px);
        }
        .login-style-user span[style*="color:Red"] {
            color: #d9534f !important;
            font-size: 12px !important;
        }
        .login-style-user a {
            color: var(--main-color) !important;
            font-size: 13px;
            text-decoration: none;
        }
        .login-style-user a:hover {
            color: var(--secondary-color) !important;
        }

        .register-cta {
            margin-top: 25px;
            padding-top: 20px;
            border-top: 1px solid #f5f5f5;
            text-align: center;
        }
        .register-cta p {
            color: var(--text-muted);
            font-size: 13.5px;
            margin-bottom: 12px;
        }

        @media (max-width: 767px) {
            .login-wrapper-user {
                flex-direction: column;
                margin: 15px 15px 30px;
            }
            .login-brand-panel-user {
                padding: 30px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="login-wrapper-user">
            <div class="login-brand-panel-user">
                <h2>sina.dh</h2>
                <p>به حساب کاربری‌ت وارد شو تا بتونی خرید کنی و سفارش‌هات رو پیگیری کنی.</p>
            </div>
            <div class="login-form-panel-user">
                <h3>ورود به حساب کاربری</h3>

                <asp:Login ID="LoginUser1" runat="server" CssClass="login-style-user"
                    UserNameLabelText="نام کاربری:"
                    PasswordLabelText="رمز عبور:"
                    LoginButtonText="ورود"
                    TitleText=""
                    DisplayRememberMe="True"
                    RememberMeText="مرا به خاطر بسپار"
                    FailureText="نام کاربری یا رمز عبور اشتباه است."
                    DestinationPageUrl="~/uzersSina/Default.aspx">
                </asp:Login>

                <div class="register-cta">
                    <p>هنوز حساب کاربری نساختی؟</p>
                    <asp:HyperLink ID="HyperLinkRegister" runat="server"
                        NavigateUrl="~/uzersSina/registerUser.aspx"
                        CssClass="btn-user-outline"
                        Text="ساخت حساب کاربری جدید">
                    </asp:HyperLink>
                </div>
            </div>
        </div>
    </div>
</asp:Content>