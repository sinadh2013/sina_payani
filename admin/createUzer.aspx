<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="createUzer.aspx.cs" Inherits="admin_createUzer" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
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

        /* نصف دوم - فرم ایجاد کاربر */
        .login-form-panel {
            flex: 1;
            background-color: #fff;
            display: flex;
            flex-direction: column;
            justify-content: center;
            padding: 40px;
            overflow-y: auto;
        }
        .login-form-panel h3 {
            margin: 0 0 25px 0;
            color: #222;
            font-weight: 700;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }

        /* هدر ویزارد */
        .wizard-header-style {
            display: none !important;
        }

        /* بدنه ویزارد */
        .wizard-content-style {
            background-color: transparent !important;
            padding: 0 !important;
            border: none !important;
        }
        .wizard-content-style table td {
            padding: 8px 5px !important;
        }
        .wizard-content-style input[type="text"],
        .wizard-content-style input[type="password"] {
            width: 100% !important;
            padding: 10px 12px !important;
            border: 1px solid #ddd !important;
            border-radius: 6px !important;
            transition: border-color 0.2s;
        }
        .wizard-content-style input[type="text"]:focus,
        .wizard-content-style input[type="password"]:focus {
            border-color: #D4AF37 !important;
            outline: none !important;
        }

        /* دکمه‌های ناوبری */
        .wizard-nav-style {
            background-color: transparent !important;
            padding: 15px 0 0 0 !important;
        }
        .wizard-nav-style input[type="submit"] {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 10px 25px !important;
            border-radius: 25px !important;
            cursor: pointer;
            transition: all 0.25s ease;
        }
        .wizard-nav-style input[type="submit"]:hover {
            background-color: #222 !important;
            color: #D4AF37 !important;
        }

        .wizard-content-style span[style*="color:Red"] {
            color: #d9534f !important;
            font-size: 12px !important;
        }

        /* واکنش‌گرا برای موبایل */
        @media (max-width: 767px) {
            .login-wrapper {
                flex-direction: column;
                margin: 20px 15px;
                min-height: auto;
            }
            .login-brand-panel {
                padding: 25px;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="login-wrapper">
            <div class="login-brand-panel">
                <h2>sina.dh</h2>
                <h3>این صفحه برای نسخه های اولیه این سایت است و در حال حاضر فعالیت خاصی ندارد.</h3>
            </div>
            <div class="login-form-panel">
                <h3>ایجاد کاربر جدید</h3>

                <asp:CreateUserWizard ID="CreateUserWizard1" runat="server"
                    HeaderStyle-CssClass="wizard-header-style"
                    StepStyle-CssClass="wizard-content-style"
                    NavigationStyle-CssClass="wizard-nav-style"
                    BorderStyle="None"
                    CreateUserButtonText="ایجاد کاربر"
                    ContinueButtonText="ادامه"
                    CompleteSuccessText="کاربر با موفقیت ایجاد شد.">
                    <WizardSteps>
                        <asp:CreateUserWizardStep ID="CreateUserWizardStep1" runat="server">
                        </asp:CreateUserWizardStep>
                        <asp:CompleteWizardStep ID="CompleteWizardStep1" runat="server">
                        </asp:CompleteWizardStep>
                    </WizardSteps>
                </asp:CreateUserWizard>
            </div>
        </div>
    </div>
</asp:Content>