<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="registerUser.aspx.cs" Inherits="uzersSina_registerUser" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .login-wrapper-user {
            display: flex;
            min-height: 500px;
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
            padding: 40px;
            overflow-y: auto;
        }
        .login-form-panel-user h3 {
            margin: 0 0 25px 0;
            color: var(--text-dark);
            font-weight: 700;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }

        .wizard-header-style-user {
            display: none !important;
        }

        .wizard-content-style-user {
            background-color: transparent !important;
            padding: 0 !important;
            border: none !important;
        }
        .wizard-content-style-user table td {
            padding: 8px 5px !important;
        }
        .wizard-content-style-user input[type="text"],
        .wizard-content-style-user input[type="password"] {
            width: 100% !important;
            padding: 10px 14px !important;
            border: 1px solid #ddd !important;
            border-radius: 8px !important;
            transition: border-color 0.2s;
        }
        .wizard-content-style-user input[type="text"]:focus,
        .wizard-content-style-user input[type="password"]:focus {
            border-color: var(--main-color) !important;
            outline: none !important;
        }

        .wizard-nav-style-user {
            background-color: transparent !important;
            padding: 15px 0 0 0 !important;
        }
        .wizard-nav-style-user input[type="submit"] {
            background: linear-gradient(135deg, var(--main-color), var(--secondary-color)) !important;
            color: #fff !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 10px 28px !important;
            border-radius: 30px !important;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        .wizard-nav-style-user input[type="submit"]:hover {
            opacity: 0.9;
            transform: translateY(-2px);
        }

        .wizard-content-style-user span[style*="color:Red"] {
            color: #d9534f !important;
            font-size: 12px !important;
        }

        .login-cta {
            margin-top: 20px;
            padding-top: 18px;
            border-top: 1px solid #f5f5f5;
            text-align: center;
        }
        .login-cta p {
            color: var(--text-muted);
            font-size: 13.5px;
            margin-bottom: 0;
        }
        .login-cta a {
            color: var(--main-color);
            font-weight: 600;
            text-decoration: none;
        }
        .login-cta a:hover {
            color: var(--secondary-color);
        }

        @media (max-width: 767px) {
            .login-wrapper-user {
                flex-direction: column;
                margin: 15px 15px 30px;
                min-height: auto;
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
                <p>با ساختن حساب کاربری، خرید و پیگیری سفارش‌هات خیلی راحت‌تر می‌شه.</p>
            </div>
            <div class="login-form-panel-user">
                <h3>ساخت حساب کاربری جدید</h3>

                <asp:CreateUserWizard ID="CreateUserWizardUser" runat="server"
                    HeaderStyle-CssClass="wizard-header-style-user"
                    StepStyle-CssClass="wizard-content-style-user"
                    NavigationStyle-CssClass="wizard-nav-style-user"
                    BorderStyle="None"
                    CreateUserButtonText="ثبت‌نام"
                    ContinueButtonText="ادامه"
                    CompleteSuccessText="حساب کاربری با موفقیت ساخته شد."
                    ContinueDestinationPageUrl="~/uzersSina/Default.aspx">
                    <WizardSteps>
                        <asp:CreateUserWizardStep ID="CreateUserWizardStep1" runat="server">
                        </asp:CreateUserWizardStep>
                        <asp:CompleteWizardStep ID="CompleteWizardStep1" runat="server">
                        </asp:CompleteWizardStep>
                    </WizardSteps>
                </asp:CreateUserWizard>

                <div class="login-cta">
                    <p>قبلاً حساب ساختی؟ <a href="~/uzersSina/loginUser.aspx" runat="server">وارد شو</a></p>
                </div>
            </div>
        </div>
    </div>
</asp:Content>