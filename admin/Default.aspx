<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="Default.aspx.cs" Inherits="admin_Default2" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        .admin-dashboard { padding: 28px 15px 45px; direction: rtl; }
        .dashboard-heading { margin: 0 0 8px; color: #222; font-weight: 800; }
        .dashboard-subtitle { color: #777; margin: 0 0 28px; }
        .dashboard-group { background: #fff; border-radius: 16px; padding: 22px; margin-bottom: 22px; box-shadow: 0 4px 20px rgba(0,0,0,.06); }
        .dashboard-group h3 { margin: 0 0 18px; color: #222; font-size: 19px; font-weight: 800; padding-bottom: 12px; border-bottom: 1px solid #eee; }
        .dashboard-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 13px; }
        .dashboard-btn { display: flex; align-items: center; gap: 11px; min-height: 62px; padding: 14px 17px; border: 1px solid #eee; border-radius: 12px; background: #f8f8f8; color: #222 !important; text-decoration: none !important; font-weight: 700; transition: .2s ease; }
        .dashboard-btn:hover { background: #222; border-color: #222; color: #D4AF37 !important; transform: translateY(-2px); box-shadow: 0 5px 14px rgba(0,0,0,.12); }
        .dashboard-icon { font-size: 22px; width: 30px; text-align: center; }
        .btn-go-user { display: inline-block; margin-top: 8px; background: #222; color: #D4AF37 !important; padding: 11px 24px; border-radius: 25px; font-weight: 700; text-decoration: none !important; transition: .2s ease; }
        .btn-go-user:hover { background: #D4AF37; color: #222 !important; }
        @media (max-width: 600px) { .dashboard-group { padding: 16px; } .dashboard-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid admin-dashboard">

        <section class="dashboard-group">
            <h3>مدیریت محصولات و فروشگاه</h3>
            <div class="dashboard-grid">
                <a class="dashboard-btn" href="brands.aspx"><span class="dashboard-icon"></span>مدیریت برند و محصولات</a>
                <a class="dashboard-btn" href="mahsoolat.aspx"><span class="dashboard-icon"></span>مدیریت کالاها</a>
                <a class="dashboard-btn" href="pinnedProductsAdmin.aspx"><span class="dashboard-icon"></span>محصولات پین‌شده</a>
                <a class="dashboard-btn" href="productImagesAdmin.aspx"><span class="dashboard-icon"></span>تصاویر محصولات</a>
                <a class="dashboard-btn" href="priceSourcesAdmin.aspx"><span class="dashboard-icon"></span>منابع قیمت</a>
                <a class="dashboard-btn" href="ordersAdmin.aspx"><span class="dashboard-icon"></span>مدیریت سفارش‌ها</a>
            </div>
        </section>

        <section class="dashboard-group">
            <h3>مدیریت کاربران و دسترسی‌ها</h3>
            <div class="dashboard-grid">
                <a class="dashboard-btn" href="Alluzers.aspx"><span class="dashboard-icon"></span>تمامی کاربران</a>
                <a class="dashboard-btn" href="createUzer.aspx"><span class="dashboard-icon"></span>اضافه کردن کاربر</a>
                <a class="dashboard-btn" href="login.aspx"><span class="dashboard-icon"></span>ورود کاربر</a>
                <a class="dashboard-btn" href="userProfilesAdmin.aspx"><span class="dashboard-icon"></span>پروفایل کاربران</a>
                <a class="dashboard-btn" href="addressesAdmin.aspx"><span class="dashboard-icon"></span>آدرس‌های کاربران</a>
                <a class="dashboard-btn" href="addRole.aspx"><span class="dashboard-icon"></span>ساخت رول</a>
                <a class="dashboard-btn" href="roleEditing.aspx"><span class="dashboard-icon"></span>مدیریت رول‌ها</a>
                <a class="dashboard-btn" href="profileFields.aspx"><span class="dashboard-icon"></span>فیلدهای پروفایل</a>
                <a class="dashboard-btn" href="customFieldsAdmin.aspx"><span class="dashboard-icon"></span>فیلدهای دلخواه پروفایل</a>
            </div>
        </section>

        <section class="dashboard-group">
            <h3> مدیریت محتوای سایت</h3>
            <div class="dashboard-grid">
                <a class="dashboard-btn" href="bannersAdmin.aspx"><span class="dashboard-icon"></span>مدیریت بنرها</a>
                <a class="dashboard-btn" href="homeSectionsAdmin.aspx"><span class="dashboard-icon"></span>بخش‌های صفحه اصلی</a>
                <a class="dashboard-btn" href="homeSectionBanners.aspx"><span class="dashboard-icon"></span>بنرهای بخش‌های صفحه اصلی</a>
                <a class="dashboard-btn" href="siteSettingsAdmin.aspx"><span class="dashboard-icon"></span>تنظیمات هدر و فوتر</a>
            </div>
        </section>

        <section class="dashboard-group">
            <h3>گزارش‌ها و تنظیمات</h3>
            <div class="dashboard-grid">
                <a class="dashboard-btn" href="Statsadmin.aspx"><span class="dashboard-icon"></span>آمار و گزارش‌ها</a>
            </div>
        </section>

        <a href="../uzersSina/Default.aspx" class="btn-go-user"> رفتن به بخش کاربری</a>
    </div>
</asp:Content>