<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="login.aspx.cs" Inherits="admin_login" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        .login-wrapper {
            display: flex;
            min-height: 500px;
            max-width: 900px;
            margin: 40px auto;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 25px rgba(0,0,0,0.1);
        }

        /* نصف اول - پنل برندینگ */
        .login-brand-panel {
            flex: 1;
            background: linear-gradient(135deg, #ffd700, #f0c000);
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 40px;
            text-align: center;
        }

            .login-brand-panel h2 {
                color: #222;
                font-weight: 800;
                font-size: 32px;
                margin-bottom: 15px;
            }

            .login-brand-panel p {
                color: #333;
                font-size: 14px;
                max-width: 250px;
                line-height: 1.8;
            }

        /* نصف دوم - فرم لاگین */
        .login-form-panel {
            flex: 1;
            background-color: #fff;
            display: flex;
            flex-direction: column;
            justify-content: center;
            padding: 40px;
        }

            .login-form-panel h3 {
                margin: 0 0 25px 0;
                color: #222;
                font-weight: 700;
                padding-bottom: 15px;
                border-bottom: 2px solid #f5f5f5;
            }

        /* استایل کنترل Login */
        .login-style table td {
            padding: 8px 5px !important;
        }

        .login-style input[type="text"],
        .login-style input[type="password"] {
            width: 100% !important;
            padding: 10px 12px !important;
            border: 1px solid #ddd !important;
            border-radius: 6px !important;
            transition: border-color 0.2s;
        }

            .login-style input[type="text"]:focus,
            .login-style input[type="password"]:focus {
                border-color: #D4AF37 !important;
                outline: none !important;
            }

        .login-style input[type="submit"] {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 10px 25px !important;
            border-radius: 25px !important;
            cursor: pointer;
            transition: all 0.25s ease;
            margin-top: 10px;
        }

            .login-style input[type="submit"]:hover {
                background-color: #222 !important;
                color: #D4AF37 !important;
            }

        .login-style span[style*="color:Red"] {
            color: #d9534f !important;
            font-size: 12px !important;
        }

        .login-style a {
            color: #222 !important;
            font-size: 13px;
            text-decoration: none;
        }

            .login-style a:hover {
                color: #D4AF37 !important;
            }

        /* نوار وضعیت کاربر (LoginName + LoginStatus) */
        .user-status-bar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-top: 20px;
            padding-top: 15px;
            border-top: 2px solid #f5f5f5;
        }

            .user-status-bar .welcome-text {
                font-size: 13px;
                color: #555;
            }

                .user-status-bar .welcome-text .login-name-style {
                    color: #222 !important;
                    font-weight: 700;
                }

        .logout-link-style {
            background-color: #fff !important;
            color: #d9534f !important;
            border: 1px solid #d9534f !important;
            padding: 5px 16px !important;
            border-radius: 20px !important;
            font-size: 12px !important;
            font-weight: 600 !important;
            text-decoration: none !important;
            transition: all 0.2s;
        }

            .logout-link-style:hover {
                background-color: #d9534f !important;
                color: #fff !important;
            }

        /* پیام‌های داخل LoginView برای وضعیت‌های مختلف کاربر */
        .loginview-style {
            margin-top: 15px;
            font-size: 13px;
            color: #555;
        }

            .loginview-style .role-badge {
                display: inline-block;
                background-color: #222;
                color: #D4AF37;
                padding: 3px 12px;
                border-radius: 15px;
                font-size: 11px;
                font-weight: 700;
                margin-inline-start: 6px;
            }

        /* واکنش‌گرا برای موبایل */
        @media (max-width: 767px) {
            .login-wrapper {
                flex-direction: column;
                margin: 20px 15px;
            }

            .login-brand-panel {
                padding: 25px;
            }

            .user-status-bar {
                flex-direction: column;
                align-items: flex-start;
                gap: 10px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid">
        <div class="login-wrapper">
            <div class="login-brand-panel">
                <h2>sina.dh</h2>
                <h4>این صفحه برای نسخه های اولیه این سایت است و در حال حاضر فعالیت خاصی ندارد.</h4>
            </div>
            <div class="login-form-panel">
                <h3>ورود به سیستم</h3>
                <asp:Login ID="Login1" runat="server" CssClass="login-style"
                    UserNameLabelText="نام کاربری:"
                    PasswordLabelText="رمز عبور:"
                    LoginButtonText="ورود"
                    TitleText=""
                    DisplayRememberMe="True"
                    RememberMeText="مرا به خاطر بسپار"
                    FailureText="نام کاربری یا رمز عبور اشتباه است.">
                </asp:Login>

                <div class="user-status-bar">
                    <span class="welcome-text">خوش اومدی،
                        <asp:LoginName ID="LoginName1" runat="server" CssClass="login-name-style" />
                    </span>
                    <asp:LoginStatus ID="LoginStatus1" runat="server"
                        LogoutText="خروج"
                        LoginText="ورود"
                        CssClass="logout-link-style" />
                </div>
                <div class="loginview-style">
                    <asp:LoginView ID="LoginView1" runat="server">
                        <AnonymousTemplate>
                            <span>برای دسترسی به امکانات مدیریتی وارد حساب کاربری‌ت شو.</span>
                        </AnonymousTemplate>
                        <LoggedInTemplate>
                            <span>وضعیت: <span class="role-badge">فعال</span></span>
                        </LoggedInTemplate>
                    </asp:LoginView>
                </div>
            </div>
        </div>
</asp:Content>
