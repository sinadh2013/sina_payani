<%@ Page Title="" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="addresses.aspx.cs" Inherits="uzersSina_addresses" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .addr-page-card {
            max-width: 750px;
            margin: 0 auto;
            background: #fff;
            border-radius: 16px;
            box-shadow: 0 6px 24px rgba(0,0,0,0.08);
            padding: 35px;
        }

            .addr-page-card h2 {
                color: var(--text-dark);
                font-weight: 800;
                font-size: 24px;
                margin-bottom: 8px;
            }

            .addr-page-card .subtitle {
                color: var(--text-muted);
                font-size: 13.5px;
                margin-bottom: 25px;
                padding-bottom: 20px;
                border-bottom: 2px solid #f5f5f5;
            }

        .addr-list {
            display: flex;
            flex-direction: column;
            gap: 12px;
            margin-bottom: 28px;
        }

        .addr-item {
            position: relative;
            border: 1px solid #eee;
            border-radius: 12px;
            padding: 14px 16px;
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 12px;
            flex-wrap: wrap;
        }

            .addr-item.is-default {
                border-color: var(--main-color);
                background-color: #f4faf7;
            }

            .addr-item .addr-title {
                font-weight: 700;
                font-size: 14.5px;
                color: var(--text-dark);
                margin-bottom: 4px;
            }

            .addr-item .default-chip {
                display: inline-block;
                background-color: var(--main-color);
                color: #fff;
                font-size: 10.5px;
                font-weight: 700;
                padding: 1px 9px;
                border-radius: 999px;
                margin-right: 6px;
                vertical-align: middle;
            }

            .addr-item .addr-text {
                font-size: 13px;
                color: var(--text-muted);
                line-height: 1.8;
            }

            .addr-item .addr-actions {
                display: flex;
                gap: 8px;
                flex-shrink: 0;
            }

                .addr-item .addr-actions a {
                    font-size: 12.5px;
                    cursor: pointer;
                }

        .addr-empty-msg {
            text-align: center;
            color: var(--text-muted);
            font-size: 14px;
            padding: 30px 0;
        }

        .addr-form-title {
            font-weight: 700;
            font-size: 15px;
            color: var(--main-color);
            margin: 10px 0 15px;
        }

        .addr-row {
            margin-bottom: 16px;
        }

            .addr-row label {
                display: block;
                font-size: 13.5px;
                font-weight: 600;
                color: var(--text-dark);
                margin-bottom: 6px;
            }

        .addr-input {
            width: 100%;
            padding: 10px 14px !important;
            border: 1px solid #ddd !important;
            border-radius: 8px !important;
            transition: border-color 0.2s;
        }

            .addr-input:focus {
                border-color: var(--main-color) !important;
                outline: none;
            }

        .addr-checkbox-row {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 18px;
            font-size: 13.5px;
            color: var(--text-dark);
        }

        .addr-form-actions {
            display: flex;
            gap: 10px;
        }

        .btn-addr-save {
            border: none;
            border-radius: 999px;
            padding: 10px 26px;
            font-size: 13.5px;
            font-weight: 700;
            color: #fff;
            cursor: pointer;
            background: linear-gradient(135deg, var(--main-color), var(--secondary-color));
        }

        .btn-addr-cancel {
            border: 1px solid #ddd;
            background: #fff;
            border-radius: 999px;
            padding: 10px 22px;
            font-size: 13.5px;
            font-weight: 600;
            color: var(--text-muted);
            cursor: pointer;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="addr-page-card">
            <h2>مکان‌های من</h2>
            <div class="subtitle">آدرس‌هایی که ثبت می‌کنی موقع پرداخت سفارش، برای انتخاب در اختیارت هستن.</div>

            <asp:Panel ID="PanelSuccessMsg" runat="server" CssClass="alert alert-success" Visible="false" style="border-radius:10px; margin-bottom:20px; font-size:13.5px;">
                <asp:Literal ID="LiteralSuccessMsg" runat="server" />
            </asp:Panel>

            <asp:Repeater ID="RepeaterAddresses" runat="server" OnItemCommand="RepeaterAddresses_ItemCommand">
                <HeaderTemplate>
                    <div class="addr-list">
                </HeaderTemplate>
                <ItemTemplate>
                    <div class='<%# Convert.ToBoolean(Eval("IsDefault")) ? "addr-item is-default" : "addr-item" %>'>
                        <div>
                            <div class="addr-title">
                                <asp:Panel ID="PanelDefaultChip" runat="server" CssClass="default-chip" style="display:inline-block;" Visible='<%# Convert.ToBoolean(Eval("IsDefault")) %>'>پیش‌فرض</asp:Panel>
                                <%# Eval("Title") %>
                            </div>
                            <div class="addr-text">
                                <%# Eval("Province") %><%# string.IsNullOrEmpty(Eval("City").ToString()) ? "" : "، " + Eval("City") %> —
                                <%# Eval("AddressDetail") %>
                                <%# string.IsNullOrEmpty(Eval("AddressDescription").ToString()) ? "" : "- " + Eval("AddressDescription") %>
                                <br />کد پستی: <%# Eval("PostalCode") %>
                            </div>
                        </div>
                        <div class="addr-actions">
                            <asp:LinkButton runat="server" CommandName="Edit" CommandArgument='<%# Eval("AddressId") %>' CssClass="btn-user-outline" style="padding:5px 14px; font-size:12px;">ویرایش</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="SetDefault" CommandArgument='<%# Eval("AddressId") %>' CssClass="btn-user-outline" style="padding:5px 14px; font-size:12px;" Visible='<%# !Convert.ToBoolean(Eval("IsDefault")) %>'>پیش‌فرض کن</asp:LinkButton>
                            <asp:LinkButton runat="server" CommandName="Delete" CommandArgument='<%# Eval("AddressId") %>' CssClass="btn-user-outline" style="padding:5px 14px; font-size:12px; color:#c0392b; border-color:#c0392b;" OnClientClick="return confirm('این آدرس حذف بشه؟');">حذف</asp:LinkButton>
                        </div>
                    </div>
                </ItemTemplate>
                <FooterTemplate>
                    </div>
                </FooterTemplate>
            </asp:Repeater>

            <asp:Label ID="LabelNoAddresses" runat="server" CssClass="addr-empty-msg" Text="هنوز هیچ آدرسی ثبت نکردی." Visible="false"></asp:Label>

            <div class="addr-form-title">
                <asp:Literal ID="LiteralFormTitle" runat="server" Text="افزودن مکان جدید" />
            </div>

            <asp:HiddenField ID="HiddenAddressId" runat="server" Value="0" />

            <div class="addr-row">
                <label>عنوان مکان (مثلاً خانه، محل کار)</label>
                <asp:TextBox ID="TextBoxTitle" runat="server" CssClass="form-control addr-input" MaxLength="50"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="TextBoxTitle" ErrorMessage="عنوان الزامیه" Display="Dynamic" CssClass="text-danger" style="font-size:12px;" ValidationGroup="AddrForm" />
            </div>

            <div class="addr-row">
                <label>آدرس کامل</label>
                <asp:TextBox ID="TextBoxAddressDetail" runat="server" CssClass="form-control addr-input" TextMode="MultiLine" Rows="3" MaxLength="500"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="TextBoxAddressDetail" ErrorMessage="آدرس الزامیه" Display="Dynamic" CssClass="text-danger" style="font-size:12px;" ValidationGroup="AddrForm" />
            </div>

            <div class="addr-row">
                <label>توضیحات تکمیلی (پلاک، واحد، طبقه - اختیاری)</label>
                <asp:TextBox ID="TextBoxAddressDescription" runat="server" CssClass="form-control addr-input" MaxLength="500"></asp:TextBox>
            </div>

            <div class="addr-row">
                <label>کد پستی *</label>
                <asp:TextBox ID="TextBoxPostalCode" runat="server" CssClass="form-control addr-input" MaxLength="10"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="TextBoxPostalCode" ErrorMessage="کد پستی الزامیه" Display="Dynamic" CssClass="text-danger" style="font-size:12px;" ValidationGroup="AddrForm" />
            </div>

            <div class="addr-row">
                <label>استان *</label>
                <asp:TextBox ID="TextBoxProvince" runat="server" CssClass="form-control addr-input" MaxLength="50"></asp:TextBox>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="TextBoxProvince" ErrorMessage="استان الزامیه" Display="Dynamic" CssClass="text-danger" style="font-size:12px;" ValidationGroup="AddrForm" />
            </div>

            <div class="addr-row">
                <label>شهر (اختیاری)</label>
                <asp:TextBox ID="TextBoxCity" runat="server" CssClass="form-control addr-input" MaxLength="50"></asp:TextBox>
            </div>

            <div class="addr-checkbox-row">
                <asp:CheckBox ID="CheckBoxIsDefault" runat="server" />
                <label for="<%= CheckBoxIsDefault.ClientID %>" style="margin:0; cursor:pointer;">این مکان به‌عنوان پیش‌فرض انتخاب بشه</label>
            </div>

            <div class="addr-form-actions">
                <asp:Button ID="ButtonSaveAddress" runat="server" Text="ذخیره‌ی مکان" CssClass="btn-addr-save" OnClick="ButtonSaveAddress_Click" ValidationGroup="AddrForm" CausesValidation="true" />
                <asp:Button ID="ButtonCancelEdit" runat="server" Text="انصراف" CssClass="btn-addr-cancel" OnClick="ButtonCancelEdit_Click" CausesValidation="false" Visible="false" />
            </div>
        </div>
    </div>
</asp:Content>
