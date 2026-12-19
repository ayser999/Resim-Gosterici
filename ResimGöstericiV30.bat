@echo off
rem ResimGosterici surum V30
chcp 65001 >nul
net session >nul 2>&1
if %errorlevel% neq 0 powershell -NoProfile -WindowStyle Hidden -Command "Start-Process -FilePath '%~f0' -Verb RunAs -WindowStyle Hidden" & exit /b
powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command "$t=[IO.File]::ReadAllText('%~f0',[Text.Encoding]::UTF8); $i=$t.IndexOf('#PS'+'START'); Invoke-Expression $t.Substring($i)"
exit /b
#PSSTART
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$appName = 'Resim Gösterici'
$target = Join-Path $env:ProgramFiles ('ResimGosterici-V30-' + (Get-Date -Format 'HHmmss'))
$exe = Join-Path $target 'ResimGosterici.exe'
$work = Join-Path $env:TEMP 'ResimGostericiBuild'
$buildOut = Join-Path $env:TEMP 'ResimGosterici-derleme.txt'
$buildErr = Join-Path $env:TEMP 'ResimGosterici-derleme-hata.txt'

$csproj = @'
<Project Sdk="Microsoft.NET.Sdk">

  <PropertyGroup>
    <OutputType>WinExe</OutputType>
    <TargetFramework>net8.0-windows10.0.19041.0</TargetFramework>
    <Nullable>enable</Nullable>
    <UseWPF>true</UseWPF>
    <ImplicitUsings>enable</ImplicitUsings>
    <AssemblyName>ResimGosterici</AssemblyName>
    <RootNamespace>ResimGosterici</RootNamespace>
    <SatelliteResourceLanguages>tr</SatelliteResourceLanguages>
    <ApplicationIcon>ResimGosterici.ico</ApplicationIcon>
  </PropertyGroup>

  <ItemGroup>
    <Resource Include="ResimGosterici.ico" />
    <Resource Include="ShotIcon.png" />
    <Resource Include="TranslateIcon.png" />
    <Resource Include="OcrIcon.png" />
  </ItemGroup>

</Project>
'@

$appXaml = @'
<Application x:Class="ResimGosterici.App"
             xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
             xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
             StartupUri="MainWindow.xaml">
    <Application.Resources />
</Application>
'@

$appCs = @'
using System.Windows;

namespace ResimGosterici;

public partial class App : Application
{
}
'@

$mainXaml = @'
<Window x:Class="ResimGosterici.MainWindow"
        xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Resim Gösterici" Icon="ResimGosterici.ico" Width="1000" Height="700"
        MinWidth="1140" MinHeight="320"
        WindowStartupLocation="CenterScreen"
        AllowDrop="True" Drop="Window_Drop"
        PreviewKeyDown="Window_PreviewKeyDown"
        SizeChanged="Window_SizeChanged"
        Background="#FFF3F6FA">

    <Window.Resources>
        <Style x:Key="Tb" TargetType="Button">
            <Setter Property="FontFamily" Value="Segoe MDL2 Assets"/>
            <Setter Property="FontSize" Value="17"/>
            <Setter Property="Width" Value="38"/>
            <Setter Property="Height" Value="36"/>
            <Setter Property="Margin" Value="1,0"/>
            <Setter Property="Foreground" Value="#FF2B3A4E"/>
            <Setter Property="Focusable" Value="False"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="bd" CornerRadius="4" Background="Transparent"
                                BorderBrush="Transparent" BorderThickness="1">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFE3EEFB"/>
                                <Setter TargetName="bd" Property="BorderBrush" Value="#FF8FB2DD"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFC9DDF5"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.35"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="TbToggle" TargetType="ToggleButton">
            <Setter Property="FontFamily" Value="Segoe UI"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="FontWeight" Value="Bold"/>
            <Setter Property="Width" Value="42"/>
            <Setter Property="Height" Value="36"/>
            <Setter Property="Margin" Value="1,0"/>
            <Setter Property="Foreground" Value="#FF2B3A4E"/>
            <Setter Property="Focusable" Value="False"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ToggleButton">
                        <Border x:Name="bd" CornerRadius="4" Background="Transparent"
                                BorderBrush="Transparent" BorderThickness="1">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFE3EEFB"/>
                                <Setter TargetName="bd" Property="BorderBrush" Value="#FF8FB2DD"/>
                            </Trigger>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFBFD8F7"/>
                                <Setter TargetName="bd" Property="BorderBrush" Value="#FF2D6CDF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="WaBtn" TargetType="Button">
            <Setter Property="Focusable" Value="False"/>
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="FontFamily" Value="Segoe UI"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Height" Value="34"/>
            <Setter Property="Padding" Value="14,0"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="bd" CornerRadius="17" Background="#FF25D366">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"
                                              Margin="{TemplateBinding Padding}"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FF1EBE5A"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FF179A49"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.4"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="ToolRb" TargetType="RadioButton">
            <Setter Property="Focusable" Value="False"/>
            <Setter Property="Margin" Value="2,2"/>
            <Setter Property="Foreground" Value="#FF2B3A4E"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="RadioButton">
                        <Border x:Name="bd" CornerRadius="4" Background="Transparent"
                                BorderBrush="Transparent" BorderThickness="1" Padding="10,5">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFE3EEFB"/>
                            </Trigger>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFBFD8F7"/>
                                <Setter TargetName="bd" Property="BorderBrush" Value="#FF2D6CDF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="TgBtn" TargetType="ToggleButton">
            <Setter Property="Focusable" Value="False"/>
            <Setter Property="Margin" Value="2,2"/>
            <Setter Property="Width" Value="30"/>
            <Setter Property="Foreground" Value="#FF2B3A4E"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ToggleButton">
                        <Border x:Name="bd" CornerRadius="4" Background="Transparent"
                                BorderBrush="#FFC5D2E2" BorderThickness="1" Padding="0,3">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFE3EEFB"/>
                            </Trigger>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFBFD8F7"/>
                                <Setter TargetName="bd" Property="BorderBrush" Value="#FF2D6CDF"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="TxtBtn" TargetType="Button">
            <Setter Property="Focusable" Value="False"/>
            <Setter Property="Margin" Value="2,2"/>
            <Setter Property="Foreground" Value="#FF2B3A4E"/>
            <Setter Property="FontSize" Value="12.5"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="bd" CornerRadius="4" Background="Transparent"
                                BorderBrush="#FFC5D2E2" BorderThickness="1" Padding="10,5">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFE3EEFB"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="#FFC9DDF5"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.4"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>

    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <!-- Çizim araçları -->
        <Border x:Name="AnnotBar" Grid.Row="0" Visibility="Collapsed"
                Background="#FFF8FAFD" BorderBrush="#FFD3DEEB" BorderThickness="0,0,0,1" Padding="8,4">
            <WrapPanel VerticalAlignment="Center">
                <RadioButton x:Name="ToolNone" GroupName="Tools" Style="{StaticResource ToolRb}" Content="Kaydır" Tag="None" IsChecked="True" Click="Tool_Click" ToolTip="Resmi sürükleyerek gez"/>
                <RadioButton GroupName="Tools" Style="{StaticResource ToolRb}" Content="Seç" Tag="Select" Click="Tool_Click" ToolTip="Çizilen şekli seç, taşı, boyutlandır"/>
                <RadioButton GroupName="Tools" Style="{StaticResource ToolRb}" Content="Fosforlu" Tag="Highlight" Click="Tool_Click" ToolTip="Fosforlu kalem (Shift/Ctrl basılı tutarak sağa çek: kaymaz)"/>
                <RadioButton GroupName="Tools" Style="{StaticResource ToolRb}" Content="Kalem" Tag="Pen" Click="Tool_Click" ToolTip="Serbest çizim kalemi"/>
                <RadioButton GroupName="Tools" Style="{StaticResource ToolRb}" Content="Çizgi" Tag="Line" Click="Tool_Click"/>
                <RadioButton GroupName="Tools" Style="{StaticResource ToolRb}" Content="Ok" Tag="Arrow" Click="Tool_Click"/>
                <RadioButton GroupName="Tools" Style="{StaticResource ToolRb}" Content="Dikdörtgen" Tag="Rect" Click="Tool_Click"/>
                <RadioButton GroupName="Tools" Style="{StaticResource ToolRb}" Content="Daire" Tag="Circle" Click="Tool_Click"/>
                <RadioButton GroupName="Tools" Style="{StaticResource ToolRb}" Content="Elips" Tag="Ellipse" Click="Tool_Click"/>
                <RadioButton GroupName="Tools" Style="{StaticResource ToolRb}" Content="Metin" Tag="Text" Click="Tool_Click" ToolTip="Resme yazı ekle; yazıya tıklayınca düzenlenir"/>
                <Rectangle Width="1" Height="24" Fill="#FFC5D2E2" Margin="8,0"/>
                <StackPanel x:Name="Palette" Orientation="Horizontal" VerticalAlignment="Center"/>
                <Rectangle Width="1" Height="24" Fill="#FFC5D2E2" Margin="8,0"/>
                <TextBlock Text="Kalınlık" VerticalAlignment="Center" Margin="0,0,6,0" Foreground="#FF52627A" FontSize="12"/>
                <Slider x:Name="ThickSlider" Width="100" Minimum="1" Maximum="60" Value="4"
                        VerticalAlignment="Center" Focusable="False" IsMoveToPointEnabled="True"
                        ValueChanged="Thick_Changed"/>
                <Rectangle Width="1" Height="24" Fill="#FFC5D2E2" Margin="8,0"/>
                <TextBlock Text="Yazı" VerticalAlignment="Center" Margin="0,0,6,0" Foreground="#FF52627A" FontSize="12"/>
                <Slider x:Name="SizeSlider" Width="90" Minimum="8" Maximum="300" Value="28"
                        VerticalAlignment="Center" Focusable="False" IsMoveToPointEnabled="True"
                        ValueChanged="Size_Changed" ToolTip="Yazı boyutu"/>
                <ToggleButton x:Name="BoldBtn" Style="{StaticResource TgBtn}" Content="K" FontWeight="Bold" ToolTip="Kalın" Click="Bold_Click"/>
                <ToggleButton x:Name="ItalicBtn" Style="{StaticResource TgBtn}" Content="E" FontStyle="Italic" ToolTip="Eğik" Click="Italic_Click"/>
                <Rectangle Width="1" Height="24" Fill="#FFC5D2E2" Margin="8,0"/>
                <Button Style="{StaticResource TxtBtn}" Content="Geri al" Click="Undo_Click" ToolTip="Ctrl+Z"/>
                <Button Style="{StaticResource TxtBtn}" Content="İleri al" Click="Redo_Click" ToolTip="Ctrl+Y veya Ctrl+Shift+Z"/>
                <Button x:Name="BtnDelAnnot" Style="{StaticResource TxtBtn}" Content="Seçileni sil" Click="DelAnnot_Click" ToolTip="Delete"/>
                <Button Style="{StaticResource TxtBtn}" Content="Temizle" Click="ClearAnnot_Click" ToolTip="Tüm çizimleri sil"/>
                <Button Style="{StaticResource TxtBtn}" Content="Kaydet" Click="SaveAnnot_Click" ToolTip="İşaretli resmi kaydet (Ctrl+S)"/>
            </WrapPanel>
        </Border>

        <!-- Resim alanı -->
        <Grid Grid.Row="1" x:Name="ViewArea" Background="#FFF3F6FA">
            <ScrollViewer x:Name="Scroller"
                          HorizontalScrollBarVisibility="Disabled"
                          VerticalScrollBarVisibility="Disabled"
                          Focusable="False"
                          PreviewMouseWheel="Scroller_PreviewMouseWheel"
                          PreviewMouseLeftButtonDown="Scroller_MouseDown"
                          PreviewMouseMove="Scroller_MouseMove"
                          PreviewMouseLeftButtonUp="Scroller_MouseUp">
                <Grid x:Name="Zoomer" HorizontalAlignment="Center" VerticalAlignment="Center">
                    <Grid x:Name="ImageHost">
                        <Image x:Name="Img" Stretch="None"
                               RenderOptions.BitmapScalingMode="HighQuality"
                               UseLayoutRounding="True"/>
                        <Canvas x:Name="Overlay" Background="Transparent" ClipToBounds="True"
                                IsHitTestVisible="False"
                                MouseLeftButtonDown="Overlay_Down"
                                MouseMove="Overlay_Move"
                                MouseLeftButtonUp="Overlay_Up"
                                MouseRightButtonUp="Overlay_RightUp"/>
                        <Canvas x:Name="SelLayer" IsHitTestVisible="False"/>
                        <Canvas x:Name="OcrLayer" IsHitTestVisible="False"/>
                    </Grid>
                </Grid>
            </ScrollViewer>

            <TextBlock x:Name="EmptyText" Text="Bir resim açmak için Ctrl+O'ya basın veya dosyayı pencereye sürükleyin."
                       HorizontalAlignment="Center" VerticalAlignment="Center"
                       Foreground="#FF6B7B8F" FontSize="15" Visibility="Collapsed"/>

            <Border x:Name="Toast" Visibility="Collapsed" Background="#E6222B38" CornerRadius="6"
                    HorizontalAlignment="Center" VerticalAlignment="Bottom" Margin="0,0,0,18" Padding="16,10">
                <TextBlock x:Name="ToastText" Foreground="White" FontSize="13" TextWrapping="Wrap" MaxWidth="520"/>
            </Border>
        </Grid>

        <!-- Alt araç çubuğu -->
        <Border x:Name="ToolBar" Grid.Row="2" BorderBrush="#FFD3DEEB" BorderThickness="0,1,0,0">
            <Border.Background>
                <LinearGradientBrush StartPoint="0,0" EndPoint="0,1">
                    <GradientStop Color="#FFFDFEFF" Offset="0"/>
                    <GradientStop Color="#FFE6EEF8" Offset="1"/>
                </LinearGradientBrush>
            </Border.Background>
            <Grid Height="52" Margin="10,0">
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="Auto"/>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>

                <StackPanel Grid.Column="0" VerticalAlignment="Center" MinWidth="150" MaxWidth="210">
                    <TextBlock x:Name="VersionText" Foreground="#FF8A99AE" FontSize="10.5"/>
                    <TextBlock x:Name="InfoText" Foreground="#FF52627A" FontSize="12" TextTrimming="CharacterEllipsis"/>
                </StackPanel>

                <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center" HorizontalAlignment="Center">
                    <Button Style="{StaticResource Tb}" Content="&#xE73F;" ToolTip="Pencereye sığdır (Ctrl+0)" Click="Fit_Click"/>
                    <Button Style="{StaticResource Tb}" Content="1:1" FontFamily="Segoe UI" FontSize="13" FontWeight="SemiBold"
                            ToolTip="Gerçek boyut (Ctrl+1)" Click="Actual_Click"/>
                    <Button Style="{StaticResource Tb}" Content="&#xE71F;" ToolTip="Uzaklaştır (-)" Click="ZoomOut_Click"/>
                    <Button Style="{StaticResource Tb}" Content="&#xE71E;" ToolTip="Yakınlaştır (+)" Click="ZoomIn_Click"/>
                    <Rectangle Width="1" Height="24" Fill="#FFC5D2E2" Margin="6,0"/>
                    <Button x:Name="BtnPrev" Style="{StaticResource Tb}" Content="&#xE72B;" Width="44" ToolTip="Önceki (←)" Click="Prev_Click"/>
                    <Button x:Name="BtnSlide" Style="{StaticResource Tb}" Content="&#xE768;" Width="44" ToolTip="Slayt gösterisi (F11)" Click="Slide_Click"/>
                    <Button x:Name="BtnNext" Style="{StaticResource Tb}" Content="&#xE72A;" Width="44" ToolTip="Sonraki (→)" Click="Next_Click"/>
                    <Rectangle Width="1" Height="24" Fill="#FFC5D2E2" Margin="6,0"/>
                    <Button Style="{StaticResource Tb}" ToolTip="Sola döndür (Ctrl+,)" Click="RotL_Click"
                            Content="&#xE7AD;" RenderTransformOrigin="0.5,0.5">
                        <Button.RenderTransform><ScaleTransform ScaleX="-1"/></Button.RenderTransform>
                    </Button>
                    <Button Style="{StaticResource Tb}" Content="&#xE7AD;" ToolTip="Sağa döndür (Ctrl+.)" Click="RotR_Click"/>
                    <Rectangle Width="1" Height="24" Fill="#FFC5D2E2" Margin="6,0"/>
                    <Button Style="{StaticResource Tb}" ToolTip="Ekran görüntüsü al: resim alanını masaüstüne kaydeder (Ctrl+C; Shift+tık: ekrandan alan seç)" Click="Shot_Click">
                        <Image Source="ShotIcon.png" Width="26" Height="26" RenderOptions.BitmapScalingMode="HighQuality"/>
                    </Button>
                    <ToggleButton x:Name="OcrBtn" Style="{StaticResource TbToggle}"
                                  ToolTip="Resimdeki yazıyı seç ve kopyala" Click="Ocr_Click">
                        <Image Source="OcrIcon.png" Width="24" Height="24" RenderOptions.BitmapScalingMode="HighQuality"/>
                    </ToggleButton>
                    <Button Style="{StaticResource Tb}" ToolTip="Çevir: ABC ile seçilen metnin dilini algılar, Türkçeye çevirir" Click="Translate_Click">
                        <Image Source="TranslateIcon.png" Width="26" Height="26" RenderOptions.BitmapScalingMode="HighQuality"/>
                    </Button>
                    <Button Style="{StaticResource Tb}" Content="&#xE749;" ToolTip="Yazdır (Ctrl+P)" Click="Print_Click"/>
                    <Button Style="{StaticResource Tb}" Content="&#xE74D;" ToolTip="Sil (Delete)" Click="Delete_Click"/>
                    <Rectangle Width="1" Height="24" Fill="#FFC5D2E2" Margin="6,0"/>
                    <Button Style="{StaticResource Tb}" Content="&#xE7A7;" ToolTip="Geri al (Ctrl+Z)" Click="Undo_Click"/>
                    <Button Style="{StaticResource Tb}" Content="&#xE7A6;" ToolTip="İleri al (Ctrl+Y)" Click="Redo_Click"/>
                    <Rectangle Width="1" Height="24" Fill="#FFC5D2E2" Margin="6,0"/>
                    <Button Style="{StaticResource Tb}" Content="&#xE70F;" ToolTip="Çizim araçları: işaretle, fosforla, şekil ekle (D)" Click="ToggleAnnot_Click"/>
                </StackPanel>

                <Button x:Name="BtnWhatsApp" Grid.Column="2" Style="{StaticResource WaBtn}"
                        HorizontalAlignment="Right" VerticalAlignment="Center"
                        Content="WhatsApp'ta Paylaş" ToolTip="Resmi WhatsApp'ta açık olan sohbete ekler" Click="WhatsApp_Click"/>
            </Grid>
        </Border>
    </Grid>
</Window>
'@

$mainCs = @'
using System.Diagnostics;
using System.IO;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using Microsoft.Win32;

namespace ResimGosterici;

public partial class MainWindow : Window
{
    // Sürüm numarası: her güncellemede kurulum dosyası üretilirken otomatik yazılır
    const string AppVersion = "V30";

    static readonly HashSet<string> Exts = new(StringComparer.OrdinalIgnoreCase)
    {
        ".jpg", ".jpeg", ".jpe", ".jfif", ".png", ".bmp", ".dib",
        ".gif", ".tif", ".tiff", ".ico", ".wdp", ".jxr"
    };

    [DllImport("shlwapi.dll", CharSet = CharSet.Unicode)]
    static extern int StrCmpLogicalW(string a, string b);

    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindow(string? cls, string? title);
    [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
    static extern uint ExtractIconEx(string file, int index, IntPtr[] large, IntPtr[] small, uint count);
    [DllImport("user32.dll")] static extern bool DestroyIcon(IntPtr h);

    // Windows Fotoğraf Görüntüleyicisi'nin (PhotoViewer.dll) ikonunu pencere simgesi yapar.
    void TrySetWindowIcon()
    {
        try
        {
            var dirs = new[]
            {
                Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
                Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86)
            };
            foreach (var dir in dirs)
            {
                var dll = Path.Combine(dir, "Windows Photo Viewer", "PhotoViewer.dll");
                if (!File.Exists(dll)) continue;

                var large = new IntPtr[1];
                var small = new IntPtr[1];
                if (ExtractIconEx(dll, 0, large, small, 1) > 0 && large[0] != IntPtr.Zero)
                {
                    var src = System.Windows.Interop.Imaging.CreateBitmapSourceFromHIcon(large[0], Int32Rect.Empty, BitmapSizeOptions.FromEmptyOptions());
                    src.Freeze();
                    Icon = src;
                    DestroyIcon(large[0]);
                    if (small[0] != IntPtr.Zero) DestroyIcon(small[0]);
                    return;
                }
            }
        }
        catch { }
    }

    static IntPtr FindWhatsAppWindow()
    {
        foreach (var p in Process.GetProcesses())
        {
            try
            {
                if (p.ProcessName.StartsWith("WhatsApp", StringComparison.OrdinalIgnoreCase)
                    && p.MainWindowHandle != IntPtr.Zero)
                    return p.MainWindowHandle;
            }
            catch { }
        }
        return FindWindow(null, "WhatsApp");
    }

    List<string> files = new();
    int index = -1;

    BitmapSource? bitmap;
    double rotation;          // 0, 90, 180, 270
    double zoom = 1;
    bool fit = true;

    readonly DispatcherTimer slideTimer = new() { Interval = TimeSpan.FromSeconds(4) };
    readonly DispatcherTimer toastTimer = new() { Interval = TimeSpan.FromSeconds(5) };

    bool isFull;
    WindowState prevState;
    WindowStyle prevStyle;
    ResizeMode prevResize;

    bool panning;
    Point panStart;
    double panH, panV;

    string? CurrentPath => index >= 0 && index < files.Count ? files[index] : null;

    public MainWindow()
    {
        InitializeComponent();
        InitAnnotUi();
        VersionText.Text = "Resim Gösterici " + AppVersion;

        slideTimer.Tick += (_, _) => Navigate(1, wrap: true);
        toastTimer.Tick += (_, _) => { toastTimer.Stop(); Toast.Visibility = Visibility.Collapsed; };

        Loaded += (_, _) =>
        {
            var args = Environment.GetCommandLineArgs();
            if (args.Length > 1 && File.Exists(args[1]))
                OpenPath(args[1]);
            else
            {
                UpdateInfo();
                UpdateButtons();
            }
        };
    }

    // ---------------------------------------------------------------- Dosya açma

    void OpenPath(string path)
    {
        path = Path.GetFullPath(path);
        var dir = Path.GetDirectoryName(path)!;

        try
        {
            files = Directory.EnumerateFiles(dir)
                             .Where(f => Exts.Contains(Path.GetExtension(f)))
                             .ToList();
        }
        catch
        {
            files = new List<string>();
        }

        files.Sort((a, b) => StrCmpLogicalW(Path.GetFileName(a), Path.GetFileName(b)));
        index = files.FindIndex(f => string.Equals(f, path, StringComparison.OrdinalIgnoreCase));
        if (index < 0)
        {
            files.Add(path);
            index = files.Count - 1;
        }
        ShowCurrent();
    }

    void OpenDialog()
    {
        var pattern = string.Join(";", Exts.Select(e => "*" + e));
        var dlg = new OpenFileDialog
        {
            Title = "Resim aç",
            Filter = $"Resim dosyaları|{pattern}|Tüm dosyalar|*.*"
        };
        if (dlg.ShowDialog(this) == true)
            OpenPath(dlg.FileName);
    }

    void Window_Drop(object sender, DragEventArgs e)
    {
        if (e.Data.GetData(DataFormats.FileDrop) is string[] dropped && dropped.Length > 0 && File.Exists(dropped[0]))
            OpenPath(dropped[0]);
    }

    // ---------------------------------------------------------------- Gösterim

    void ShowCurrent()
    {
        var path = CurrentPath;
        LoadAnnotations();
        if (path == null)
        {
            Img.Source = null;
            bitmap = null;
            Title = "Resim Gösterici " + AppVersion;
            EmptyText.Visibility = Visibility.Visible;
            UpdateInfo();
            UpdateButtons();
            return;
        }

        EmptyText.Visibility = Visibility.Collapsed;
        try
        {
            var bmp = new BitmapImage();
            bmp.BeginInit();
            bmp.CacheOption = BitmapCacheOption.OnLoad;   // dosyayı kilitlemez (silme için gerekli)
            bmp.UriSource = new Uri(path);
            bmp.EndInit();
            bmp.Freeze();

            bitmap = bmp;
            rotation = st?.Rotation ?? ReadExifRotation(path);
            fit = true;
            Img.Source = bmp;
            UpdateScaleDefaults();
            Title = Path.GetFileName(path) + " - Resim Gösterici " + AppVersion;
            ApplyZoom();
            OcrOnImageChanged();
        }
        catch
        {
            bitmap = null;
            Img.Source = null;
            Title = Path.GetFileName(path) + " (açılamadı) - Resim Gösterici " + AppVersion;
            ShowToast("Bu dosya açılamadı: " + Path.GetFileName(path));
            UpdateInfo();
        }
        UpdateButtons();
    }

    static double ReadExifRotation(string path)
    {
        try
        {
            using var fs = File.OpenRead(path);
            var frame = BitmapFrame.Create(fs, BitmapCreateOptions.DelayCreation, BitmapCacheOption.None);
            if (frame.Metadata is BitmapMetadata m && m.ContainsQuery("System.Photo.Orientation")
                && m.GetQuery("System.Photo.Orientation") is ushort o)
            {
                return o switch { 3 => 180, 6 => 90, 8 => 270, _ => 0 };
            }
        }
        catch { }
        return 0;
    }

    void ApplyZoom()
    {
        if (bitmap == null) { UpdateInfo(); return; }

        rotation = ((rotation % 360) + 360) % 360;
        bool swap = ((int)rotation / 90) % 2 != 0;
        double w = swap ? bitmap.Height : bitmap.Width;
        double h = swap ? bitmap.Width : bitmap.Height;

        if (fit)
        {
            double vw = Math.Max(1, Scroller.ActualWidth - 2);
            double vh = Math.Max(1, Scroller.ActualHeight - 2);
            zoom = Math.Min(1.0, Math.Min(vw / w, vh / h));
            Scroller.HorizontalScrollBarVisibility = ScrollBarVisibility.Disabled;
            Scroller.VerticalScrollBarVisibility = ScrollBarVisibility.Disabled;
        }
        else
        {
            Scroller.HorizontalScrollBarVisibility = ScrollBarVisibility.Auto;
            Scroller.VerticalScrollBarVisibility = ScrollBarVisibility.Auto;
        }

        Zoomer.LayoutTransform = new TransformGroup
        {
            Children =
            {
                new RotateTransform(rotation),
                new ScaleTransform(zoom, zoom)
            }
        };
        UpdateInfo();
        UpdateSelectionVisuals();
        DrawOcrLayer();
    }

    void UpdateInfo()
    {
        if (CurrentPath == null || bitmap == null)
        {
            InfoText.Text = files.Count > 0 && index >= 0 ? $"{index + 1} / {files.Count}" : "";
            return;
        }
        InfoText.Text = $"{index + 1} / {files.Count}   •   {bitmap.PixelWidth}×{bitmap.PixelHeight}   •   %{Math.Round(zoom * 100)}";
    }

    void UpdateButtons()
    {
        bool has = CurrentPath != null && bitmap != null;
        BtnPrev.IsEnabled = files.Count > 1;
        BtnNext.IsEnabled = files.Count > 1;
        BtnWhatsApp.IsEnabled = has;
        BtnSlide.Content = slideTimer.IsEnabled ? "\uE769" : "\uE768";
    }

    void ShowToast(string text, double seconds = 5)
    {
        ToastText.Text = text;
        Toast.Visibility = Visibility.Visible;
        toastTimer.Stop();
        toastTimer.Interval = TimeSpan.FromSeconds(seconds);
        toastTimer.Start();
    }

    // ---------------------------------------------------------------- Gezinme

    void Navigate(int step, bool wrap = false)
    {
        if (files.Count == 0) return;
        int n = index + step;
        if (n < 0) n = wrap ? files.Count - 1 : 0;
        if (n >= files.Count) n = wrap ? 0 : files.Count - 1;
        if (n == index) return;
        index = n;
        ShowCurrent();
    }

    void Prev_Click(object s, RoutedEventArgs e) => Navigate(-1, wrap: true);
    void Next_Click(object s, RoutedEventArgs e) => Navigate(1, wrap: true);

    // ---------------------------------------------------------------- Yakınlaştırma / döndürme

    void ZoomBy(double factor)
    {
        if (bitmap == null) return;
        fit = false;
        zoom = Math.Clamp(zoom * factor, 0.05, 16);
        ApplyZoom();
    }

    void Fit_Click(object s, RoutedEventArgs e) { fit = true; ApplyZoom(); }
    void Actual_Click(object s, RoutedEventArgs e) { if (bitmap == null) return; fit = false; zoom = 1; ApplyZoom(); }
    void ZoomIn_Click(object s, RoutedEventArgs e) => ZoomBy(1.25);
    void ZoomOut_Click(object s, RoutedEventArgs e) => ZoomBy(0.8);
    void RotL_Click(object s, RoutedEventArgs e) => RotateBy(-90);
    void RotR_Click(object s, RoutedEventArgs e) => RotateBy(90);

    void Window_SizeChanged(object sender, SizeChangedEventArgs e)
    {
        if (fit) ApplyZoom();
    }

    void Scroller_PreviewMouseWheel(object sender, MouseWheelEventArgs e)
    {
        if (Keyboard.Modifiers == ModifierKeys.Control)
        {
            ZoomBy(e.Delta > 0 ? 1.15 : 1 / 1.15);
            e.Handled = true;
        }
        else if (fit)
        {
            Navigate(e.Delta > 0 ? -1 : 1);
            e.Handled = true;
        }
    }

    void Scroller_MouseDown(object sender, MouseButtonEventArgs e)
    {
        if (tool != ATool.None) return;
        if (e.ClickCount == 2 && bitmap != null)
        {
            if (fit) { fit = false; zoom = 1; } else fit = true;
            ApplyZoom();
            e.Handled = true;
            return;
        }
        if (!fit)
        {
            panning = true;
            panStart = e.GetPosition(Scroller);
            panH = Scroller.HorizontalOffset;
            panV = Scroller.VerticalOffset;
            Scroller.CaptureMouse();
            Scroller.Cursor = Cursors.SizeAll;
        }
    }

    void Scroller_MouseMove(object sender, MouseEventArgs e)
    {
        if (!panning) return;
        var p = e.GetPosition(Scroller);
        Scroller.ScrollToHorizontalOffset(panH - (p.X - panStart.X));
        Scroller.ScrollToVerticalOffset(panV - (p.Y - panStart.Y));
    }

    void Scroller_MouseUp(object sender, MouseButtonEventArgs e)
    {
        if (!panning) return;
        panning = false;
        Scroller.ReleaseMouseCapture();
        Scroller.Cursor = Cursors.Arrow;
    }

    // ---------------------------------------------------------------- Slayt gösterisi / tam ekran

    void Slide_Click(object s, RoutedEventArgs e) => ToggleSlideshow();

    void ToggleSlideshow()
    {
        if (bitmap == null && files.Count == 0) return;
        if (slideTimer.IsEnabled) { StopSlideshow(); return; }
        EnterFull();
        slideTimer.Start();
        UpdateButtons();
    }

    void StopSlideshow()
    {
        slideTimer.Stop();
        ExitFull();
        UpdateButtons();
    }

    void EnterFull()
    {
        if (isFull) return;
        prevState = WindowState; prevStyle = WindowStyle; prevResize = ResizeMode;
        WindowStyle = WindowStyle.None;
        ResizeMode = ResizeMode.NoResize;
        WindowState = WindowState.Normal;
        WindowState = WindowState.Maximized;
        ToolBar.Visibility = Visibility.Collapsed;
        AnnotBar.Visibility = Visibility.Collapsed;
        ViewArea.Background = Brushes.Black;
        Background = Brushes.Black;
        isFull = true;
        Dispatcher.BeginInvoke(new Action(ApplyZoom), DispatcherPriority.Loaded);
    }

    void ExitFull()
    {
        if (!isFull) return;
        WindowStyle = prevStyle;
        ResizeMode = prevResize;
        WindowState = prevState;
        ToolBar.Visibility = Visibility.Visible;
        AnnotBar.Visibility = annotOpen ? Visibility.Visible : Visibility.Collapsed;
        var light = (Brush)new BrushConverter().ConvertFrom("#FFF3F6FA")!;
        ViewArea.Background = light;
        Background = light;
        isFull = false;
        Dispatcher.BeginInvoke(new Action(ApplyZoom), DispatcherPriority.Loaded);
    }

    // ---------------------------------------------------------------- Kopyala / yazdır / sil

    BitmapSource? GetRotatedBitmap()
    {
        if (bitmap == null) return null;
        if (rotation == 0) return bitmap;
        var tb = new TransformedBitmap(bitmap, new RotateTransform(rotation));
        tb.Freeze();
        return tb;
    }

    void Copy_Click(object s, RoutedEventArgs e)
    {
        var src = RenderAnnotated();
        if (src == null) return;
        try
        {
            Clipboard.SetImage(src);
            ShowToast("Resim panoya kopyalandı.");
        }
        catch
        {
            ShowToast("Panoya kopyalanamadı, tekrar deneyin.");
        }
    }

    void Print_Click(object s, RoutedEventArgs e)
    {
        var src = RenderAnnotated();
        if (src == null) return;

        var dlg = new PrintDialog();
        if (dlg.ShowDialog() != true) return;

        double pw = dlg.PrintableAreaWidth, ph = dlg.PrintableAreaHeight;
        double scale = Math.Min(pw / src.Width, ph / src.Height);
        double w = src.Width * scale, h = src.Height * scale;

        var dv = new DrawingVisual();
        using (var dc = dv.RenderOpen())
            dc.DrawImage(src, new Rect((pw - w) / 2, (ph - h) / 2, w, h));

        dlg.PrintVisual(dv, Path.GetFileName(CurrentPath ?? "Resim"));
    }

    void Delete_Click(object s, RoutedEventArgs e) => DeleteCurrent();

    void DeleteCurrent()
    {
        var path = CurrentPath;
        if (path == null) return;

        var r = MessageBox.Show(this,
            $"\"{Path.GetFileName(path)}\" dosyasını Geri Dönüşüm Kutusu'na taşımak istiyor musunuz?",
            "Resim Gösterici", MessageBoxButton.YesNo, MessageBoxImage.Question);
        if (r != MessageBoxResult.Yes) return;

        try
        {
            Img.Source = null;
            Microsoft.VisualBasic.FileIO.FileSystem.DeleteFile(path,
                Microsoft.VisualBasic.FileIO.UIOption.OnlyErrorDialogs,
                Microsoft.VisualBasic.FileIO.RecycleOption.SendToRecycleBin);
        }
        catch (Exception ex)
        {
            MessageBox.Show(this, "Dosya silinemedi:\n" + ex.Message, "Hata", MessageBoxButton.OK, MessageBoxImage.Error);
            ShowCurrent();
            return;
        }

        states.Remove(path);
        files.RemoveAt(index);
        if (index >= files.Count) index = files.Count - 1;
        ShowCurrent();
    }

    // ---------------------------------------------------------------- WhatsApp

    Window? waPopup;

    async void WhatsApp_Click(object s, RoutedEventArgs e)
    {
        if (CurrentPath == null || bitmap == null) return;

        if (waPopup != null)
        {
            waPopup.Activate();
            return;
        }

        var path = GetSharePath();
        if (path == null) return;

        ShowWhatsAppPopup(path);          // uyarı penceresi
        await LaunchWhatsAppAsync();      // aynı anda WhatsApp açılır
    }

    TextBlock? waStatusText;

    static void WaLog(string msg)
    {
        try
        {
            File.AppendAllText(Path.Combine(Path.GetTempPath(), "ResimGosterici-whatsapp.txt"),
                DateTime.Now.ToString("HH:mm:ss ") + msg + Environment.NewLine);
        }
        catch { }
    }

    void WaStatus(string msg)
    {
        WaLog(msg);
        if (waStatusText != null) waStatusText.Text = msg;
    }

    // Windows'un "arka plandaki uygulama öne geçemez" kısıtını aşmak için ALT tuşu hilesi kullanılır.
    static void ForceForeground(IntPtr h)
    {
        if (IsIconic(h)) ShowWindow(h, 9);   // SW_RESTORE
        else ShowWindow(h, 5);               // SW_SHOW
        keybd_event(0x12, 0, 0, UIntPtr.Zero);          // ALT basılı
        SetForegroundWindow(h);
        keybd_event(0x12, 0, 0x0002, UIntPtr.Zero);     // ALT bırak
    }

    static bool WhatsAppProcessRunning()
    {
        try
        {
            foreach (var p in Process.GetProcesses())
            {
                try
                {
                    if (p.ProcessName.StartsWith("WhatsApp", StringComparison.OrdinalIgnoreCase))
                        return true;
                }
                catch { }
            }
        }
        catch { }
        return false;
    }

    async Task<bool> WaitForWhatsAppAsync(int totalMs)
    {
        for (int waited = 0; waited < totalMs; waited += 250)
        {
            await Task.Delay(250);
            if (FindWhatsAppWindow() != IntPtr.Zero || WhatsAppProcessRunning()) return true;
        }
        return false;
    }

    // Başlat menüsündeki uygulama listesinden WhatsApp'ın AppUserModelID değerini bulur (Mağaza sürümü için).
    static string? FindStartAppId()
    {
        try
        {
            var psi = new ProcessStartInfo("powershell.exe",
                "-NoProfile -NonInteractive -Command \"(Get-StartApps | Where-Object { $_.Name -like '*WhatsApp*' } | Select-Object -First 1).AppID\"")
            {
                UseShellExecute = false,
                RedirectStandardOutput = true,
                CreateNoWindow = true
            };
            using var proc = Process.Start(psi);
            if (proc == null) return null;
            var output = proc.StandardOutput.ReadToEnd().Trim();
            proc.WaitForExit(8000);
            if (string.IsNullOrWhiteSpace(output)) return null;
            return output.Split('\n')[0].Trim();
        }
        catch { return null; }
    }

    async Task LaunchWhatsAppAsync()
    {
        WaStatus("WhatsApp aranıyor...");
        var wa = FindWhatsAppWindow();
        bool processSeen = wa != IntPtr.Zero || WhatsAppProcessRunning();

        if (wa == IntPtr.Zero && !processSeen)
        {
            var attempts = new List<(string, Func<Task>)>();
            void Add(string name, Func<Task> run) => attempts.Add((name, run));

            Add("whatsapp: bağlantısı", () =>
            {
                Process.Start(new ProcessStartInfo("whatsapp:") { UseShellExecute = true });
                return Task.CompletedTask;
            });

            Add("komut satırı (start)", () =>
            {
                Process.Start(new ProcessStartInfo("cmd.exe", "/c start \"\" whatsapp:")
                {
                    UseShellExecute = false,
                    CreateNoWindow = true
                });
                return Task.CompletedTask;
            });

            Add("Başlat menüsü uygulaması", async () =>
            {
                var id = await Task.Run(FindStartAppId);
                if (id == null) throw new InvalidOperationException("Başlat menüsünde WhatsApp bulunamadı");
                Process.Start(new ProcessStartInfo("explorer.exe", "shell:AppsFolder\\" + id) { UseShellExecute = true });
            });

            Add("Mağaza uygulama kimliği", () =>
            {
                Process.Start(new ProcessStartInfo("explorer.exe",
                    "shell:AppsFolder\\5319275A.WhatsAppDesktop_cv1g1gvanyjgm!App") { UseShellExecute = true });
                return Task.CompletedTask;
            });

            Add("klasik kurulum", () =>
            {
                var exe = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                                       "WhatsApp", "WhatsApp.exe");
                if (!File.Exists(exe)) throw new FileNotFoundException("WhatsApp.exe bulunamadı: " + exe);
                Process.Start(new ProcessStartInfo(exe) { UseShellExecute = true });
                return Task.CompletedTask;
            });

            Add("Başlat menüsü kısayolu", () =>
            {
                var dirs = new[]
                {
                    Environment.GetFolderPath(Environment.SpecialFolder.CommonStartMenu),
                    Environment.GetFolderPath(Environment.SpecialFolder.StartMenu)
                };
                foreach (var dir in dirs)
                {
                    try
                    {
                        var lnk = Directory.EnumerateFiles(dir, "WhatsApp*.lnk", System.IO.SearchOption.AllDirectories).FirstOrDefault();
                        if (lnk != null)
                        {
                            Process.Start(new ProcessStartInfo(lnk) { UseShellExecute = true });
                            return Task.CompletedTask;
                        }
                    }
                    catch { }
                }
                throw new FileNotFoundException("WhatsApp kısayolu bulunamadı");
            });

            foreach (var (name, run) in attempts)
            {
                WaStatus("WhatsApp başlatılıyor (" + name + ")...");
                try { await run(); }
                catch (Exception ex) { WaLog(name + " başarısız: " + ex.Message); continue; }

                WaLog(name + " çalıştırıldı, WhatsApp bekleniyor");
                if (await WaitForWhatsAppAsync(10000)) { processSeen = true; break; }
                WaLog(name + ": 10 sn içinde WhatsApp görünmedi");
            }
        }

        // Süreç başladı; pencerenin ekrana gelmesini bekle (en fazla 20 sn), sonra öne getir.
        if (wa == IntPtr.Zero && processSeen)
        {
            WaStatus("WhatsApp açılıyor, pencere bekleniyor...");
            for (int i = 0; i < 80 && wa == IntPtr.Zero; i++)
            {
                wa = FindWhatsAppWindow();
                if (wa == IntPtr.Zero) await Task.Delay(250);
            }
        }

        if (wa != IntPtr.Zero)
        {
            ForceForeground(wa);
            WaStatus("WhatsApp açıldı. Kişiyi seçip Gönder'e basın.");
            return;
        }

        if (processSeen || WhatsAppProcessRunning())
        {
            WaStatus("WhatsApp çalışıyor ama penceresi görünmüyor. Görev çubuğundan veya saatin yanındaki simgeden açın.");
            return;
        }

        WaStatus("WhatsApp uygulaması bulunamadı. WhatsApp Web açılıyor.");
        try { Process.Start(new ProcessStartInfo("https://web.whatsapp.com") { UseShellExecute = true }); }
        catch { }
    }

    void ShowWhatsAppPopup(string path)
    {
        const double W = 400, H = 265;
        var area = SystemParameters.WorkArea;

        var win = new Window
        {
            Title = "WhatsApp'ta Paylaş",
            Width = W,
            Height = H,
            ResizeMode = ResizeMode.NoResize,
            WindowStyle = WindowStyle.ToolWindow,
            Topmost = true,
            Owner = this,
            ShowInTaskbar = false,
            Background = Brushes.White,
            WindowStartupLocation = WindowStartupLocation.Manual,
            Left = area.Right - W - 20,
            Top = area.Bottom - H - 20
        };

        var warn = new TextBlock
        {
            Text = "WhatsApp'ta kişiyi seçin",
            Foreground = Brushes.Red,
            FontWeight = FontWeights.Bold,
            FontSize = 15,
            TextWrapping = TextWrapping.Wrap
        };

        var gray = new SolidColorBrush(Color.FromRgb(82, 98, 122));

        var info = new TextBlock
        {
            Text = "Gönderilecek resim: " + Path.GetFileName(path),
            Foreground = gray,
            FontSize = 12,
            Margin = new Thickness(0, 12, 0, 0),
            TextTrimming = TextTrimming.CharacterEllipsis
        };

        var hint = new TextBlock
        {
            Text = "Sonrasında Gönder'e tıklayın",
            Foreground = new SolidColorBrush(Color.FromRgb(0, 71, 255)),   // parlak parlamento mavisi
            FontWeight = FontWeights.Bold,
            FontSize = 15,
            Margin = new Thickness(0, 6, 0, 0),
            TextWrapping = TextWrapping.Wrap
        };

        var status = new TextBlock
        {
            Text = "WhatsApp başlatılıyor...",
            Foreground = gray,
            FontSize = 11,
            Margin = new Thickness(0, 6, 0, 0),
            TextWrapping = TextWrapping.Wrap
        };
        waStatusText = status;

        var send = new Button
        {
            Content = "Gönder",
            Width = 110,
            Height = 34,
            Margin = new Thickness(0, 0, 8, 0),
            Background = new SolidColorBrush(Color.FromRgb(37, 211, 102)),
            Foreground = Brushes.White,
            FontWeight = FontWeights.SemiBold,
            FontSize = 13
        };

        var cancel = new Button { Content = "İptal", Width = 80, Height = 34 };

        var buttons = new StackPanel
        {
            Orientation = Orientation.Horizontal,
            HorizontalAlignment = HorizontalAlignment.Right,
            Margin = new Thickness(0, 16, 0, 0)
        };
        buttons.Children.Add(send);
        buttons.Children.Add(cancel);

        var root = new StackPanel { Margin = new Thickness(18) };
        root.Children.Add(warn);
        root.Children.Add(hint);
        root.Children.Add(info);
        root.Children.Add(status);
        root.Children.Add(buttons);
        win.Content = root;

        cancel.Click += (_, _) => win.Close();
        win.Closed += (_, _) => { waPopup = null; waStatusText = null; };
        send.Click += async (_, _) =>
        {
            send.IsEnabled = false;
            await SendToWhatsAppAsync(path, win, warn);
            if (waPopup != null) send.IsEnabled = true;
        };

        waPopup = win;
        win.Show();
    }

    async Task SendToWhatsAppAsync(string path, Window popup, TextBlock warn)
    {
        // 1) Resmi "kopyalanmış dosya" olarak panoya koy.
        bool copied = false;
        for (int i = 0; i < 5 && !copied; i++)
        {
            try
            {
                var list = new System.Collections.Specialized.StringCollection { path };
                Clipboard.SetFileDropList(list);
                copied = true;
            }
            catch { await Task.Delay(100); }
        }
        if (!copied)
        {
            warn.Text = "Resim panoya kopyalanamadı, tekrar deneyin.";
            return;
        }

        // 2) WhatsApp penceresi var mı?
        var wa = FindWhatsAppWindow();
        if (wa == IntPtr.Zero)
        {
            warn.Text = "WhatsApp penceresi bulunamadı. WhatsApp açılınca kişiyi seçip tekrar Gönder'e basın.";
            _ = LaunchWhatsAppAsync();
            return;
        }

        // 3) Uyarı penceresini kapat ve WhatsApp'a geç.
        popup.Close();
        await Task.Delay(150);

        var self = new WindowInteropHelper(this).Handle;
        ForceForeground(wa);

        bool switched = false;
        for (int i = 0; i < 15; i++)
        {
            await Task.Delay(100);
            var fg = GetForegroundWindow();
            if (fg != IntPtr.Zero && fg != self) { switched = true; break; }
            SetForegroundWindow(wa);
        }

        if (!switched)
        {
            ShowToast("WhatsApp penceresine geçilemedi. Resim panoda: sohbette Ctrl+V yapın.");
            return;
        }

        // 4) Seçili sohbete yapıştır (Ctrl+V): resim sohbet ekranına eklenir.
        await Task.Delay(600);
        const byte VK_CONTROL = 0x11, VK_V = 0x56;
        const uint KEYUP = 0x0002;
        keybd_event(VK_CONTROL, 0, 0, UIntPtr.Zero);
        keybd_event(VK_V, 0, 0, UIntPtr.Zero);
        keybd_event(VK_V, 0, KEYUP, UIntPtr.Zero);
        keybd_event(VK_CONTROL, 0, KEYUP, UIntPtr.Zero);
    }

    // ---------------------------------------------------------------- Klavye

    void Window_PreviewKeyDown(object sender, KeyEventArgs e)
    {
        // Yazı kutusunda yazarken kısayol tuşları devreye girmesin
        if (editBox != null && editBox.IsKeyboardFocusWithin) return;

        bool ctrl = Keyboard.Modifiers.HasFlag(ModifierKeys.Control);
        e.Handled = true;

        switch (e.Key)
        {
            case Key.Left: case Key.PageUp: case Key.Back: Navigate(-1, wrap: true); break;
            case Key.Right: case Key.PageDown: case Key.Space: Navigate(1, wrap: true); break;
            case Key.Home: if (files.Count > 0) { index = 0; ShowCurrent(); } break;
            case Key.End: if (files.Count > 0) { index = files.Count - 1; ShowCurrent(); } break;
            case Key.Delete: if (!DeleteSelectedAnnot()) DeleteCurrent(); break;
            case Key.F11: ToggleSlideshow(); break;
            case Key.Escape:
                if (isFull) StopSlideshow();
                else if (tool == ATool.OcrSelect && HasOcrSelection) ClearOcrSelection();
                else if (selected != null) SelectAnnot(null);
                else e.Handled = false;
                break;
            case Key.Add: case Key.OemPlus: ZoomBy(1.25); break;
            case Key.Subtract: case Key.OemMinus: ZoomBy(0.8); break;
            case Key.D0 when ctrl: case Key.NumPad0 when ctrl: fit = true; ApplyZoom(); break;
            case Key.D1 when ctrl: case Key.NumPad1 when ctrl: Actual_Click(this, e); break;
            case Key.OemComma when ctrl: RotateBy(-90); break;
            case Key.OemPeriod when ctrl: RotateBy(90); break;
            case Key.O when ctrl: OpenDialog(); break;
            case Key.Z when ctrl:
                if (Keyboard.Modifiers.HasFlag(ModifierKeys.Shift)) RedoAnnot(); else UndoAnnot();
                break;
            case Key.Y when ctrl: RedoAnnot(); break;
            case Key.S when ctrl: SaveAnnot_Click(this, e); break;
            case Key.D when !ctrl: ToggleAnnotBar(); break;
            case Key.C when ctrl:
                if (tool == ATool.OcrSelect) CopyOcrText(); else Shot_Click(this, e);
                break;
            case Key.A when ctrl:
                if (tool == ATool.OcrSelect) SelectAllOcr(); else e.Handled = false;
                break;
            case Key.P when ctrl: Print_Click(this, e); break;
            default: e.Handled = false; break;
        }
    }
}
'@

$annotCs = @'
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using Microsoft.Win32;
using Shapes = System.Windows.Shapes;

namespace ResimGosterici;

public partial class MainWindow
{
    // ------------------------------------------------------------------ Tür tanımları

    enum ATool { None, Select, Highlight, Pen, Line, Arrow, Rect, Circle, Ellipse, Text, OcrSelect }
    enum AKind { Pen, Highlight, Line, Arrow, Rect, Ellipse, Text }
    enum Drag { None, Create, Move, Resize, Ocr }

    sealed class Annot
    {
        public AKind Kind;
        public List<Point> Pts = new();
        public Color Color;
        public double Thickness;
        public FrameworkElement? Shape;

        // Metin için
        public string Text = "";
        public double FontSize = 28;
        public bool Bold;
        public bool Italic;
        public Size TextSize;

        public Annot Clone() => new Annot
        {
            Kind = Kind,
            Pts = new List<Point>(Pts),
            Color = Color,
            Thickness = Thickness,
            Text = Text,
            FontSize = FontSize,
            Bold = Bold,
            Italic = Italic,
            TextSize = TextSize
        };
    }

    // Geri al / ileri al için tam durum görüntüsü (çizimler + döndürme)
    sealed class Snap
    {
        public List<Annot> Items = new();
        public double Rotation;
    }

    sealed class AnnotState
    {
        public List<Annot> Items = new();
        public Stack<Snap> Undo = new();    // sınırsız
        public Stack<Snap> Redo = new();    // sınırsız
        public double? Rotation;
    }

    // ------------------------------------------------------------------ Durum

    static readonly string[] PaletteHex =
    {
        "#FFF200", "#B8FF2E", "#6EF2A0", "#5CE1FF", "#8FB8FF", "#C9A7FF", "#FF8AD8",
        "#FFB347", "#FF6B6B", "#E5201B", "#1E5BFF", "#000000", "#FFFFFF"
    };

    ATool tool = ATool.None;
    Color curColor = Color.FromRgb(0xFF, 0xF2, 0x00);
    readonly Dictionary<string, AnnotState> states = new(StringComparer.OrdinalIgnoreCase);
    AnnotState? st;
    Annot? selected;
    Annot? drawing;
    bool annotOpen;
    bool suppressUi;
    Annot? thickUndoFor;

    Drag drag = Drag.None;
    Point dragStart;
    List<Point>? dragOrigPts;
    int handleIdx = -1;
    bool dragMoved;
    Snap? pendingBefore;

    bool HasAnnotations => st != null && st.Items.Count > 0;

    // ------------------------------------------------------------------ Başlangıç

    void InitAnnotUi()
    {
        foreach (var hex in PaletteHex)
        {
            var c = (Color)ColorConverter.ConvertFromString(hex);
            var sw = new Border
            {
                Width = 22,
                Height = 22,
                CornerRadius = new CornerRadius(4),
                Margin = new Thickness(2),
                Background = new SolidColorBrush(c),
                BorderBrush = new SolidColorBrush(Color.FromRgb(160, 172, 190)),
                BorderThickness = new Thickness(1),
                Cursor = Cursors.Hand,
                Tag = c,
                ToolTip = hex
            };
            sw.MouseLeftButtonDown += (_, e) => { PickColor(c); e.Handled = true; };
            Palette.Children.Add(sw);
        }
        UpdatePaletteSelection();
        UpdateAnnotButtons();
    }

    void UpdatePaletteSelection()
    {
        foreach (var b in Palette.Children.OfType<Border>())
        {
            bool on = b.Tag is Color tc && tc == curColor;
            b.BorderBrush = new SolidColorBrush(on ? Color.FromRgb(30, 91, 255) : Color.FromRgb(160, 172, 190));
            b.BorderThickness = new Thickness(on ? 3 : 1);
        }
    }

    void UpdateAnnotButtons()
    {
        BtnDelAnnot.IsEnabled = selected != null;
    }

    void SetThickness(double v)
    {
        suppressUi = true;
        ThickSlider.Value = v;
        suppressUi = false;
    }

    // ------------------------------------------------------------------ Araç çubuğu olayları

    void ToggleAnnot_Click(object s, RoutedEventArgs e) => ToggleAnnotBar();

    void ToggleAnnotBar()
    {
        annotOpen = !annotOpen;
        AnnotBar.Visibility = annotOpen ? Visibility.Visible : Visibility.Collapsed;
        if (!annotOpen && tool != ATool.OcrSelect)
        {
            ToolNone.IsChecked = true;
            SetTool(ATool.None);
        }
        Dispatcher.BeginInvoke(new Action(ApplyZoom), System.Windows.Threading.DispatcherPriority.Loaded);
    }

    void Tool_Click(object sender, RoutedEventArgs e)
    {
        if (sender is FrameworkElement fe && fe.Tag is string name && Enum.TryParse<ATool>(name, out var t))
            SetTool(t);
    }

    void SetTool(ATool t)
    {
        tool = t;
        Overlay.IsHitTestVisible = t != ATool.None;
        Overlay.Cursor = (t == ATool.None || t == ATool.Select) ? Cursors.Arrow
                       : (t == ATool.Text || t == ATool.OcrSelect) ? Cursors.IBeam : Cursors.Cross;

        CommitText();
        OcrBtn.IsChecked = t == ATool.OcrSelect;
        SyncToolRadios(t);
        if (t != ATool.OcrSelect)
        {
            ocrSel = new HashSet<int>();
            OcrLayer.Children.Clear();
            ocrRects = new List<Shapes.Rectangle>();
            ocrMarqueeShape = null;
        }
        if (t != ATool.Select) SelectAnnot(null);

        if (t == ATool.Highlight) SetThickness(24 * imgScale);
        else if (t != ATool.None && t != ATool.Select && t != ATool.Text && t != ATool.OcrSelect) SetThickness(4 * imgScale);

        UpdateSelectionVisuals();
    }

    void PickColor(Color c)
    {
        curColor = c;
        UpdatePaletteSelection();
        if (editAnnot != null && editBox != null)
        {
            editAnnot.Color = c;
            ApplyTextBoxStyle(editBox, editAnnot);
            return;
        }
        if (selected != null && st != null)
        {
            PushUndo(Snapshot());
            selected.Color = c;
            RefreshShape(selected);
        }
    }

    void Thick_Changed(object sender, RoutedPropertyChangedEventArgs<double> e)
    {
        if (!IsLoaded || suppressUi || st == null || selected == null || selected.Kind == AKind.Text) return;
        if (thickUndoFor != selected)
        {
            PushUndo(Snapshot());
            thickUndoFor = selected;
        }
        selected.Thickness = ThickSlider.Value;
        RefreshShape(selected);
        UpdateSelectionVisuals();
    }

    void Undo_Click(object s, RoutedEventArgs e) => UndoAnnot();

    void Redo_Click(object s, RoutedEventArgs e) => RedoAnnot();

    void DelAnnot_Click(object s, RoutedEventArgs e) => DeleteSelectedAnnot();

    void ClearAnnot_Click(object s, RoutedEventArgs e)
    {
        CommitText();
        if (st == null || st.Items.Count == 0) return;
        PushUndo(Snapshot());
        foreach (var a in st.Items)
            if (a.Shape != null) Overlay.Children.Remove(a.Shape);
        st.Items = new List<Annot>();
        SelectAnnot(null);
    }

    void SaveAnnot_Click(object s, RoutedEventArgs e)
    {
        var src = RenderAnnotated();
        var cur = CurrentPath;
        if (src == null || cur == null) return;

        var dlg = new SaveFileDialog
        {
            Title = "Resmi kaydet",
            Filter = "PNG resim|*.png|JPEG resim|*.jpg",
            DefaultExt = ".png",
            FileName = Path.GetFileNameWithoutExtension(cur) + "-isaretli",
            InitialDirectory = Path.GetDirectoryName(cur)
        };
        if (dlg.ShowDialog(this) != true) return;

        try
        {
            var ext = Path.GetExtension(dlg.FileName).ToLowerInvariant();
            BitmapEncoder enc = (ext == ".jpg" || ext == ".jpeg")
                ? new JpegBitmapEncoder { QualityLevel = 92 }
                : new PngBitmapEncoder();
            enc.Frames.Add(BitmapFrame.Create(src));
            using var fs = File.Create(dlg.FileName);
            enc.Save(fs);
            ShowToast("Kaydedildi: " + Path.GetFileName(dlg.FileName));
        }
        catch (Exception ex)
        {
            ShowToast("Kaydedilemedi: " + ex.Message);
        }
    }

    // ------------------------------------------------------------------ Resme bağlı çizim durumu

    void LoadAnnotations()
    {
        CommitText();
        Overlay.Children.Clear();
        SelLayer.Children.Clear();
        selected = null;
        drawing = null;
        drag = Drag.None;
        thickUndoFor = null;

        var path = CurrentPath;
        if (path == null)
        {
            st = null;
            UpdateAnnotButtons();
            return;
        }

        if (!states.TryGetValue(path, out var s))
        {
            s = new AnnotState();
            states[path] = s;
        }
        st = s;
        foreach (var a in st.Items)
        {
            a.Shape = null;
            RefreshShape(a);
        }
        UpdateAnnotButtons();
    }

    Snap Snapshot() => new Snap
    {
        Items = st!.Items.Select(a => a.Clone()).ToList(),
        Rotation = rotation
    };

    void PushUndo(Snap snap)
    {
        if (st == null) return;
        st.Undo.Push(snap);
        st.Redo.Clear();      // yeni işlemden sonra ileri alınacak bir şey kalmaz
    }

    void UndoAnnot()
    {
        CommitText();
        if (st == null || st.Undo.Count == 0) return;
        var current = Snapshot();
        var snap = st.Undo.Pop();
        st.Redo.Push(current);
        RestoreSnap(snap);
    }

    void RedoAnnot()
    {
        CommitText();
        if (st == null || st.Redo.Count == 0) return;
        var current = Snapshot();
        var snap = st.Redo.Pop();
        st.Undo.Push(current);
        RestoreSnap(snap);
    }

    void RestoreSnap(Snap snap)
    {
        foreach (var a in st!.Items)
            if (a.Shape != null) Overlay.Children.Remove(a.Shape);

        st.Items = snap.Items;
        foreach (var a in st.Items)
        {
            a.Shape = null;
            RefreshShape(a);
        }

        rotation = snap.Rotation;
        st.Rotation = rotation;
        SelectAnnot(null);
        ApplyZoom();
    }

    void RotateBy(double deg)
    {
        if (bitmap == null) return;
        CommitText();
        if (st != null) PushUndo(Snapshot());
        rotation = ((rotation + deg) % 360 + 360) % 360;
        if (st != null) st.Rotation = rotation;
        ApplyZoom();
    }

    bool DeleteSelectedAnnot()
    {
        if (st == null || selected == null) return false;
        PushUndo(Snapshot());
        if (selected.Shape != null) Overlay.Children.Remove(selected.Shape);
        st.Items.Remove(selected);
        SelectAnnot(null);
        return true;
    }

    void SelectAnnot(Annot? a)
    {
        selected = a;
        thickUndoFor = null;
        if (a != null)
        {
            suppressUi = true;
            if (a.Kind == AKind.Text)
            {
                SizeSlider.Value = a.FontSize;
                BoldBtn.IsChecked = a.Bold;
                ItalicBtn.IsChecked = a.Italic;
            }
            else
            {
                ThickSlider.Value = a.Thickness;
            }
            suppressUi = false;
            curColor = a.Color;
            UpdatePaletteSelection();
        }
        UpdateSelectionVisuals();
        UpdateAnnotButtons();
    }

    // ------------------------------------------------------------------ Şekil oluşturma

    void RefreshShape(Annot a)
    {
        // Serbest çizimlerde şekli yeniden kurmadan noktaları güncelle (hızlı yol)
        if (a.Shape is Shapes.Polyline pl && (a.Kind == AKind.Pen || a.Kind == AKind.Highlight))
        {
            var br = new SolidColorBrush(a.Color);
            br.Freeze();
            pl.Stroke = br;
            pl.StrokeThickness = a.Thickness;
            pl.Points = new PointCollection(a.Pts);
            return;
        }

        int idx = a.Shape != null ? Overlay.Children.IndexOf(a.Shape) : -1;
        if (a.Shape != null) Overlay.Children.Remove(a.Shape);
        a.Shape = BuildShape(a);
        if (a.Kind == AKind.Text)
        {
            a.Shape.Measure(new Size(double.PositiveInfinity, double.PositiveInfinity));
            a.TextSize = a.Shape.DesiredSize;
        }
        if (idx >= 0 && idx <= Overlay.Children.Count) Overlay.Children.Insert(idx, a.Shape);
        else Overlay.Children.Add(a.Shape);
    }

    static FrameworkElement BuildShape(Annot a)
    {
        var brush = new SolidColorBrush(a.Color);
        brush.Freeze();

        switch (a.Kind)
        {
            case AKind.Pen:
                return new Shapes.Polyline
                {
                    Points = new PointCollection(a.Pts),
                    Stroke = brush,
                    StrokeThickness = a.Thickness,
                    StrokeLineJoin = PenLineJoin.Round,
                    StrokeStartLineCap = PenLineCap.Round,
                    StrokeEndLineCap = PenLineCap.Round,
                    IsHitTestVisible = false
                };

            case AKind.Highlight:
                return new Shapes.Polyline
                {
                    Points = new PointCollection(a.Pts),
                    Stroke = brush,
                    StrokeThickness = a.Thickness,
                    Opacity = 0.45,
                    StrokeLineJoin = PenLineJoin.Bevel,
                    StrokeStartLineCap = PenLineCap.Flat,   // uçlar düz: aşağı/yukarı taşma olmaz
                    StrokeEndLineCap = PenLineCap.Flat,
                    IsHitTestVisible = false
                };

            case AKind.Line:
                return new Shapes.Line
                {
                    X1 = a.Pts[0].X,
                    Y1 = a.Pts[0].Y,
                    X2 = a.Pts[1].X,
                    Y2 = a.Pts[1].Y,
                    Stroke = brush,
                    StrokeThickness = a.Thickness,
                    StrokeStartLineCap = PenLineCap.Round,
                    StrokeEndLineCap = PenLineCap.Round,
                    IsHitTestVisible = false
                };

            case AKind.Arrow:
                return new Shapes.Path
                {
                    Data = ArrowGeometry(a.Pts[0], a.Pts[1], a.Thickness),
                    Stroke = brush,
                    StrokeThickness = a.Thickness,
                    StrokeStartLineCap = PenLineCap.Round,
                    StrokeEndLineCap = PenLineCap.Round,
                    StrokeLineJoin = PenLineJoin.Round,
                    IsHitTestVisible = false
                };

            case AKind.Text:
            {
                var tbk = new TextBlock
                {
                    Text = a.Text,
                    FontFamily = new FontFamily("Segoe UI"),
                    FontSize = a.FontSize,
                    FontWeight = a.Bold ? FontWeights.Bold : FontWeights.Normal,
                    FontStyle = a.Italic ? FontStyles.Italic : FontStyles.Normal,
                    Foreground = brush,
                    IsHitTestVisible = false
                };
                Canvas.SetLeft(tbk, a.Pts[0].X);
                Canvas.SetTop(tbk, a.Pts[0].Y);
                return tbk;
            }

            case AKind.Rect:
            {
                var b = BoundsOf(a.Pts);
                var r = new Shapes.Rectangle
                {
                    Width = b.Width,
                    Height = b.Height,
                    Stroke = brush,
                    StrokeThickness = a.Thickness,
                    StrokeLineJoin = PenLineJoin.Round,
                    IsHitTestVisible = false
                };
                Canvas.SetLeft(r, b.Left);
                Canvas.SetTop(r, b.Top);
                return r;
            }

            default:
            {
                var b = BoundsOf(a.Pts);
                var el = new Shapes.Ellipse
                {
                    Width = b.Width,
                    Height = b.Height,
                    Stroke = brush,
                    StrokeThickness = a.Thickness,
                    IsHitTestVisible = false
                };
                Canvas.SetLeft(el, b.Left);
                Canvas.SetTop(el, b.Top);
                return el;
            }
        }
    }

    static Geometry ArrowGeometry(Point a, Point b, double thickness)
    {
        var g = new StreamGeometry();
        using (var ctx = g.Open())
        {
            ctx.BeginFigure(a, false, false);
            ctx.LineTo(b, true, true);

            double len = Math.Max(14, thickness * 4.5);
            double ang = Math.Atan2(b.Y - a.Y, b.X - a.X);
            double spread = Math.PI / 7;
            var p1 = new Point(b.X - len * Math.Cos(ang - spread), b.Y - len * Math.Sin(ang - spread));
            var p2 = new Point(b.X - len * Math.Cos(ang + spread), b.Y - len * Math.Sin(ang + spread));

            ctx.BeginFigure(p1, false, false);
            ctx.LineTo(b, true, true);
            ctx.LineTo(p2, true, true);
        }
        g.Freeze();
        return g;
    }

    // ------------------------------------------------------------------ Geometri yardımcıları

    static Rect BoundsOf(IList<Point> pts)
    {
        double x1 = pts.Min(p => p.X), y1 = pts.Min(p => p.Y);
        double x2 = pts.Max(p => p.X), y2 = pts.Max(p => p.Y);
        return new Rect(x1, y1, x2 - x1, y2 - y1);
    }

    static double Dist(Point a, Point b)
    {
        double dx = a.X - b.X, dy = a.Y - b.Y;
        return Math.Sqrt(dx * dx + dy * dy);
    }

    static double DistToSegment(Point p, Point a, Point b)
    {
        double dx = b.X - a.X, dy = b.Y - a.Y;
        double len2 = dx * dx + dy * dy;
        if (len2 < 1e-9) return Dist(p, a);
        double t = Math.Clamp(((p.X - a.X) * dx + (p.Y - a.Y) * dy) / len2, 0, 1);
        return Dist(p, new Point(a.X + t * dx, a.Y + t * dy));
    }

    static Point SnapAngle(Point origin, Point p)
    {
        double dx = p.X - origin.X, dy = p.Y - origin.Y;
        double len = Math.Sqrt(dx * dx + dy * dy);
        if (len < 1e-6) return p;
        double step = Math.PI / 4;
        double ang = Math.Round(Math.Atan2(dy, dx) / step) * step;
        return new Point(origin.X + len * Math.Cos(ang), origin.Y + len * Math.Sin(ang));
    }

    static Point MakeSquare(Point origin, Point p)
    {
        double dx = p.X - origin.X, dy = p.Y - origin.Y;
        double d = Math.Max(Math.Abs(dx), Math.Abs(dy));
        return new Point(origin.X + (dx < 0 ? -d : d), origin.Y + (dy < 0 ? -d : d));
    }

    Point ClampToImage(Point p) => new Point(
        Math.Clamp(p.X, 0, Math.Max(0, Overlay.ActualWidth)),
        Math.Clamp(p.Y, 0, Math.Max(0, Overlay.ActualHeight)));

    static bool ModifierHeld() =>
        Keyboard.Modifiers.HasFlag(ModifierKeys.Shift) || Keyboard.Modifiers.HasFlag(ModifierKeys.Control);

    // ------------------------------------------------------------------ Fare olayları

    void Overlay_Down(object sender, MouseButtonEventArgs e)
    {
        if (tool == ATool.None || bitmap == null || st == null) return;

        // Açık yazı kutusunun içine tıklandıysa düzenlemeye devam et
        if (editBox != null && e.OriginalSource is Visual v
            && (ReferenceEquals(v, editBox) || editBox.IsAncestorOf(v)))
            return;

        var p = ClampToImage(e.GetPosition(Overlay));
        CommitText();   // başka yere tıklandı: açık metin düzenlemesini bitir

        if (tool == ATool.Text)
        {
            BeginTextEdit(FindTextAt(p), p);   // metne tıklanırsa düzenle, boşluğa tıklanırsa yeni metin
            e.Handled = true;
            return;
        }

        if (tool == ATool.OcrSelect) BeginOcrSelect(p);
        else if (tool == ATool.Select) BeginSelectDrag(p);
        else BeginCreate(p);

        if (drag != Drag.None)
        {
            Overlay.CaptureMouse();
            e.Handled = true;
        }
    }

    void Overlay_Move(object sender, MouseEventArgs e)
    {
        if (drag == Drag.None) return;
        var p = ClampToImage(e.GetPosition(Overlay));
        bool mod = ModifierHeld();

        switch (drag)
        {
            case Drag.Create: UpdateCreate(p, mod); break;
            case Drag.Move: MoveSelected(p); break;
            case Drag.Resize: ResizeSelected(p, mod); break;
            case Drag.Ocr: UpdateOcrSelect(p); break;
        }
    }

    void Overlay_Up(object sender, MouseButtonEventArgs e)
    {
        if (drag == Drag.None) return;
        Overlay.ReleaseMouseCapture();
        var d = drag;
        drag = Drag.None;

        if (d == Drag.Create)
        {
            FinishCreate();
        }
        else if (dragMoved && st != null && pendingBefore != null)
        {
            PushUndo(pendingBefore);
        }

        // Metne sürüklemeden tıklandıysa: düzenleme aç
        Annot? editTarget = (d == Drag.Move && !dragMoved && selected != null && selected.Kind == AKind.Text)
            ? selected : null;

        pendingBefore = null;
        UpdateSelectionVisuals();

        if (d == Drag.Ocr) FinishOcrSelect();
        if (editTarget != null) BeginTextEdit(editTarget, editTarget.Pts[0]);
    }

    // ------------------------------------------------------------------ Çizim

    void BeginCreate(Point p)
    {
        AKind kind = tool switch
        {
            ATool.Highlight => AKind.Highlight,
            ATool.Pen => AKind.Pen,
            ATool.Line => AKind.Line,
            ATool.Arrow => AKind.Arrow,
            ATool.Rect => AKind.Rect,
            _ => AKind.Ellipse
        };

        pendingBefore = Snapshot();
        var a = new Annot { Kind = kind, Color = curColor, Thickness = ThickSlider.Value };
        a.Pts.Add(p);
        a.Pts.Add(p);
        drawing = a;
        st!.Items.Add(a);
        RefreshShape(a);
        SelectAnnot(null);
        drag = Drag.Create;
        dragStart = p;
    }

    void UpdateCreate(Point p, bool mod)
    {
        var a = drawing;
        if (a == null) return;
        var s0 = a.Pts[0];

        switch (a.Kind)
        {
            case AKind.Highlight:
            case AKind.Pen:
                if (mod)
                {
                    // Shift/Ctrl basılı: kalem kaymaz, başlangıç satırında düz gider
                    Point q;
                    if (a.Kind == AKind.Highlight || Math.Abs(p.X - s0.X) >= Math.Abs(p.Y - s0.Y))
                        q = new Point(p.X, s0.Y);
                    else
                        q = new Point(s0.X, p.Y);
                    a.Pts = new List<Point> { s0, q };
                }
                else if (Dist(a.Pts[^1], p) >= 1.5)
                {
                    a.Pts.Add(p);
                }
                break;

            case AKind.Line:
            case AKind.Arrow:
                a.Pts[1] = mod ? SnapAngle(s0, p) : p;
                break;

            default: // Rect, Ellipse
                a.Pts[1] = (mod || tool == ATool.Circle) ? MakeSquare(s0, p) : p;
                break;
        }
        RefreshShape(a);
    }

    void FinishCreate()
    {
        var a = drawing;
        drawing = null;
        if (a == null || st == null) return;

        var b = BoundsOf(a.Pts);
        bool ok = a.Kind switch
        {
            AKind.Pen => true,
            AKind.Highlight => b.Width >= 3 || b.Height >= 3,
            AKind.Line or AKind.Arrow => Dist(a.Pts[0], a.Pts[1]) >= 3,
            _ => b.Width >= 3 && b.Height >= 3
        };

        if (!ok)
        {
            if (a.Shape != null) Overlay.Children.Remove(a.Shape);
            st.Items.Remove(a);
            return;
        }

        if (pendingBefore != null) PushUndo(pendingBefore);
    }

    // ------------------------------------------------------------------ Seçme / taşıma / boyutlandırma

    void BeginSelectDrag(Point p)
    {
        if (selected != null)
        {
            int h = HitHandle(selected, p);
            if (h >= 0)
            {
                StartDrag(Drag.Resize, p, h);
                return;
            }
        }

        Annot? hit = null;
        for (int i = st!.Items.Count - 1; i >= 0; i--)
        {
            if (HitAnnot(st.Items[i], p)) { hit = st.Items[i]; break; }
        }

        SelectAnnot(hit);
        if (hit != null) StartDrag(Drag.Move, p, -1);
    }

    void StartDrag(Drag d, Point p, int h)
    {
        drag = d;
        dragStart = p;
        handleIdx = h;
        dragOrigPts = new List<Point>(selected!.Pts);
        pendingBefore = Snapshot();
        dragMoved = false;
    }

    void MoveSelected(Point p)
    {
        var a = selected;
        if (a == null || dragOrigPts == null) return;
        double dx = p.X - dragStart.X, dy = p.Y - dragStart.Y;
        if (Math.Abs(dx) > 0.01 || Math.Abs(dy) > 0.01) dragMoved = true;

        a.Pts = dragOrigPts.Select(q => new Point(q.X + dx, q.Y + dy)).ToList();
        RefreshShape(a);
        UpdateSelectionVisuals();
    }

    void ResizeSelected(Point p, bool mod)
    {
        var a = selected;
        if (a == null || dragOrigPts == null) return;
        var orig = dragOrigPts;
        dragMoved = true;

        if (a.Kind == AKind.Line || a.Kind == AKind.Arrow)
        {
            var other = orig[1 - handleIdx];
            a.Pts[handleIdx] = mod ? SnapAngle(other, p) : p;
        }
        else
        {
            var ob = BoundsOf(orig);
            var corners = new[]
            {
                new Point(ob.Left, ob.Top), new Point(ob.Right, ob.Top),
                new Point(ob.Right, ob.Bottom), new Point(ob.Left, ob.Bottom)
            };
            var fixedPt = corners[(handleIdx + 2) % 4];
            var q = p;
            bool shape2 = a.Kind == AKind.Rect || a.Kind == AKind.Ellipse;
            if (mod && shape2) q = MakeSquare(fixedPt, p);

            var nb = new Rect(
                Math.Min(fixedPt.X, q.X), Math.Min(fixedPt.Y, q.Y),
                Math.Abs(q.X - fixedPt.X), Math.Abs(q.Y - fixedPt.Y));

            if (shape2)
            {
                a.Pts = new List<Point> { new Point(nb.Left, nb.Top), new Point(nb.Right, nb.Bottom) };
            }
            else
            {
                double sx = ob.Width > 0.01 ? nb.Width / ob.Width : 1;
                double sy = ob.Height > 0.01 ? nb.Height / ob.Height : 1;
                a.Pts = orig.Select(pt => new Point(
                    nb.Left + (pt.X - ob.Left) * sx,
                    nb.Top + (pt.Y - ob.Top) * sy)).ToList();
            }
        }
        RefreshShape(a);
        UpdateSelectionVisuals();
    }

    List<Point> HandlePoints(Annot a)
    {
        if (a.Kind == AKind.Text) return new List<Point>();
        if (a.Kind == AKind.Line || a.Kind == AKind.Arrow)
            return new List<Point> { a.Pts[0], a.Pts[1] };

        var b = BoundsOf(a.Pts);
        return new List<Point>
        {
            new Point(b.Left, b.Top), new Point(b.Right, b.Top),
            new Point(b.Right, b.Bottom), new Point(b.Left, b.Bottom)
        };
    }

    int HitHandle(Annot a, Point p)
    {
        double tol = 9 / Math.Max(zoom, 0.05);
        var hs = HandlePoints(a);
        for (int i = 0; i < hs.Count; i++)
            if (Dist(p, hs[i]) <= tol) return i;
        return -1;
    }

    bool HitAnnot(Annot a, Point p)
    {
        double tol = Math.Max(8 / Math.Max(zoom, 0.05), a.Thickness / 2 + 3);

        switch (a.Kind)
        {
            case AKind.Line:
            case AKind.Arrow:
                return DistToSegment(p, a.Pts[0], a.Pts[1]) <= tol;

            case AKind.Pen:
            case AKind.Highlight:
                for (int i = 1; i < a.Pts.Count; i++)
                    if (DistToSegment(p, a.Pts[i - 1], a.Pts[i]) <= tol) return true;
                return false;

            case AKind.Text:
            {
                var r = AnnotBounds(a);
                r.Inflate(tol, tol);
                return r.Contains(p);
            }

            case AKind.Rect:
            {
                var b = BoundsOf(a.Pts);
                var tl = new Point(b.Left, b.Top);
                var tr = new Point(b.Right, b.Top);
                var br = new Point(b.Right, b.Bottom);
                var bl = new Point(b.Left, b.Bottom);
                return DistToSegment(p, tl, tr) <= tol || DistToSegment(p, tr, br) <= tol
                    || DistToSegment(p, br, bl) <= tol || DistToSegment(p, bl, tl) <= tol;
            }

            default:
            {
                var b = BoundsOf(a.Pts);
                double rx = b.Width / 2, ry = b.Height / 2;
                if (rx < 1 || ry < 1) return false;
                double cx = b.Left + rx, cy = b.Top + ry;
                double v = Math.Sqrt(Math.Pow((p.X - cx) / rx, 2) + Math.Pow((p.Y - cy) / ry, 2));
                return Math.Abs(v - 1) * Math.Min(rx, ry) <= tol;
            }
        }
    }

    // ------------------------------------------------------------------ Seçim görünümü

    void UpdateSelectionVisuals()
    {
        SelLayer.Children.Clear();
        if (selected == null || tool != ATool.Select) return;

        double inv = 1 / Math.Max(zoom, 0.05);
        var blue = new SolidColorBrush(Color.FromRgb(30, 91, 255));

        var b = AnnotBounds(selected);
        double pad = selected.Kind == AKind.Text ? 4 : selected.Thickness / 2 + 3;
        var frame = new Shapes.Rectangle
        {
            Width = b.Width + 2 * pad,
            Height = b.Height + 2 * pad,
            Stroke = blue,
            StrokeThickness = 1 * inv,
            StrokeDashArray = new DoubleCollection { 4, 3 },
            IsHitTestVisible = false
        };
        Canvas.SetLeft(frame, b.Left - pad);
        Canvas.SetTop(frame, b.Top - pad);
        SelLayer.Children.Add(frame);

        double size = 10 * inv;
        foreach (var hp in HandlePoints(selected))
        {
            var h = new Shapes.Rectangle
            {
                Width = size,
                Height = size,
                Fill = Brushes.White,
                Stroke = blue,
                StrokeThickness = 1.5 * inv,
                IsHitTestVisible = false
            };
            Canvas.SetLeft(h, hp.X - size / 2);
            Canvas.SetTop(h, hp.Y - size / 2);
            SelLayer.Children.Add(h);
        }
    }

    // ------------------------------------------------------------------ Metin

    TextBox? editBox;
    Annot? editAnnot;
    bool editIsNew;
    Snap? editBefore;
    double imgScale = 1;

    static Rect AnnotBounds(Annot a) =>
        a.Kind == AKind.Text ? new Rect(a.Pts[0], a.TextSize) : BoundsOf(a.Pts);

    Annot? FindTextAt(Point p)
    {
        if (st == null) return null;
        double pad = 6 / Math.Max(zoom, 0.05);
        for (int i = st.Items.Count - 1; i >= 0; i--)
        {
            var a = st.Items[i];
            if (a.Kind != AKind.Text) continue;
            var r = AnnotBounds(a);
            r.Inflate(pad, pad);
            if (r.Contains(p)) return a;
        }
        return null;
    }

    void ApplyTextBoxStyle(TextBox tb, Annot a)
    {
        tb.FontFamily = new FontFamily("Segoe UI");
        tb.FontSize = a.FontSize;
        tb.FontWeight = a.Bold ? FontWeights.Bold : FontWeights.Normal;
        tb.FontStyle = a.Italic ? FontStyles.Italic : FontStyles.Normal;
        tb.Foreground = new SolidColorBrush(a.Color);

        // Açık renkli yazı için koyu, koyu renkli yazı için açık yarı saydam zemin
        double lum = (0.299 * a.Color.R + 0.587 * a.Color.G + 0.114 * a.Color.B) / 255.0;
        tb.Background = new SolidColorBrush(lum > 0.6 ? Color.FromArgb(120, 0, 0, 0) : Color.FromArgb(120, 255, 255, 255));
        tb.CaretBrush = new SolidColorBrush(lum > 0.6 ? Colors.White : Colors.Black);
    }

    void BeginTextEdit(Annot? existing, Point pos)
    {
        CommitText();
        if (st == null) return;

        editIsNew = existing == null;
        editBefore = Snapshot();

        if (existing != null)
        {
            editAnnot = existing;
            suppressUi = true;
            SizeSlider.Value = existing.FontSize;
            BoldBtn.IsChecked = existing.Bold;
            ItalicBtn.IsChecked = existing.Italic;
            suppressUi = false;
            curColor = existing.Color;
            UpdatePaletteSelection();
            if (existing.Shape != null) existing.Shape.Visibility = Visibility.Hidden;
            SelectAnnot(null);
        }
        else
        {
            editAnnot = new Annot
            {
                Kind = AKind.Text,
                Color = curColor,
                Thickness = 1,
                Text = "",
                FontSize = SizeSlider.Value,
                Bold = BoldBtn.IsChecked == true,
                Italic = ItalicBtn.IsChecked == true
            };
            editAnnot.Pts.Add(pos);
        }

        var a = editAnnot;
        var tb = new TextBox
        {
            Text = a.Text,
            AcceptsReturn = true,
            TextWrapping = TextWrapping.NoWrap,
            Padding = new Thickness(0),
            MinWidth = a.FontSize * 3,
            BorderBrush = new SolidColorBrush(Color.FromRgb(30, 91, 255)),
            BorderThickness = new Thickness(Math.Max(1, 1.5 / Math.Max(zoom, 0.05)))
        };
        ApplyTextBoxStyle(tb, a);
        Canvas.SetLeft(tb, a.Pts[0].X - tb.BorderThickness.Left);
        Canvas.SetTop(tb, a.Pts[0].Y - tb.BorderThickness.Top);

        tb.PreviewKeyDown += (_, e) =>
        {
            if (e.Key == Key.Escape)
            {
                CancelText();
                e.Handled = true;
            }
            else if (e.Key == Key.Enter && Keyboard.Modifiers.HasFlag(ModifierKeys.Control))
            {
                CommitText();
                e.Handled = true;
            }
        };
        tb.LostKeyboardFocus += (_, _) =>
            Dispatcher.BeginInvoke(new Action(() => { if (editBox == tb) CommitText(); }),
                System.Windows.Threading.DispatcherPriority.Background);

        editBox = tb;
        Overlay.Children.Add(tb);
        Dispatcher.BeginInvoke(new Action(() =>
        {
            tb.Focus();
            Keyboard.Focus(tb);
            if (!editIsNew) tb.SelectAll();
            else tb.CaretIndex = tb.Text.Length;
        }), System.Windows.Threading.DispatcherPriority.Input);
    }

    void CommitText()
    {
        if (editBox == null || editAnnot == null || st == null) return;

        var tb = editBox;
        var a = editAnnot;
        bool isNew = editIsNew;
        var before = editBefore;
        editBox = null;
        editAnnot = null;
        editBefore = null;

        Overlay.Children.Remove(tb);
        string text = tb.Text;

        if (isNew)
        {
            if (string.IsNullOrWhiteSpace(text)) return;
            a.Text = text;
            if (before != null) PushUndo(before);
            st.Items.Add(a);
            a.Shape = null;
            RefreshShape(a);
            return;
        }

        int idx = st.Items.IndexOf(a);
        if (string.IsNullOrWhiteSpace(text))
        {
            // metin tamamen silindi: şekli kaldır
            if (before != null) PushUndo(before);
            if (a.Shape != null) Overlay.Children.Remove(a.Shape);
            st.Items.Remove(a);
            SelectAnnot(null);
            return;
        }

        bool changed = true;
        if (before != null && idx >= 0 && idx < before.Items.Count)
        {
            var o = before.Items[idx];
            changed = o.Text != text || o.Color != a.Color || o.FontSize != a.FontSize
                      || o.Bold != a.Bold || o.Italic != a.Italic;
        }
        a.Text = text;
        if (changed && before != null) PushUndo(before);
        RefreshShape(a);
    }

    void CancelText()
    {
        if (editBox == null || editAnnot == null || st == null) return;

        var tb = editBox;
        var a = editAnnot;
        bool isNew = editIsNew;
        var before = editBefore;
        editBox = null;
        editAnnot = null;
        editBefore = null;

        Overlay.Children.Remove(tb);
        if (isNew || before == null) return;

        int idx = st.Items.IndexOf(a);
        if (idx >= 0 && idx < before.Items.Count)
        {
            var o = before.Items[idx];
            a.Text = o.Text;
            a.Color = o.Color;
            a.FontSize = o.FontSize;
            a.Bold = o.Bold;
            a.Italic = o.Italic;
        }
        RefreshShape(a);
    }

    void Size_Changed(object sender, RoutedPropertyChangedEventArgs<double> e)
    {
        if (!IsLoaded || suppressUi) return;

        if (editAnnot != null && editBox != null)
        {
            editAnnot.FontSize = SizeSlider.Value;
            ApplyTextBoxStyle(editBox, editAnnot);
            return;
        }

        if (st == null || selected == null || selected.Kind != AKind.Text) return;
        if (thickUndoFor != selected)
        {
            PushUndo(Snapshot());
            thickUndoFor = selected;
        }
        selected.FontSize = SizeSlider.Value;
        RefreshShape(selected);
        UpdateSelectionVisuals();
    }

    void Bold_Click(object s, RoutedEventArgs e) => ApplyTextFormat();

    void Italic_Click(object s, RoutedEventArgs e) => ApplyTextFormat();

    void ApplyTextFormat()
    {
        bool bold = BoldBtn.IsChecked == true;
        bool italic = ItalicBtn.IsChecked == true;

        if (editAnnot != null && editBox != null)
        {
            editAnnot.Bold = bold;
            editAnnot.Italic = italic;
            ApplyTextBoxStyle(editBox, editAnnot);
            return;
        }

        if (st == null || selected == null || selected.Kind != AKind.Text) return;
        PushUndo(Snapshot());
        selected.Bold = bold;
        selected.Italic = italic;
        RefreshShape(selected);
        UpdateSelectionVisuals();
    }

    // Büyük resimlerde varsayılan kalınlık/yazı boyutu resme göre ölçeklenir.
    void UpdateScaleDefaults()
    {
        if (bitmap == null) return;
        imgScale = Math.Max(1, Math.Min(bitmap.Width, bitmap.Height) / 900.0);

        suppressUi = true;
        ThickSlider.Maximum = Math.Max(60, 60 * imgScale);
        SizeSlider.Maximum = Math.Max(300, 300 * imgScale);
        SizeSlider.Value = Math.Max(14, 26 * imgScale);
        suppressUi = false;

        SetThickness(tool == ATool.Highlight ? 24 * imgScale : 4 * imgScale);
    }

    // ------------------------------------------------------------------ Dışa aktarma (kopyala / yazdır / kaydet / WhatsApp)

    // Çizimleri resmin üstüne işleyip (döndürme dahil) tek bir resim üretir.
    BitmapSource? RenderAnnotated()
    {
        CommitText();
        if (bitmap == null) return null;
        if (st == null || st.Items.Count == 0) return GetRotatedBitmap();

        var prev = SelLayer.Visibility;
        var prevOcr = OcrLayer.Visibility;
        SelLayer.Visibility = Visibility.Collapsed;
        OcrLayer.Visibility = Visibility.Collapsed;
        try
        {
            ImageHost.UpdateLayout();
            int pw = bitmap.PixelWidth, ph = bitmap.PixelHeight;
            double w = Math.Max(1, ImageHost.ActualWidth);
            double h = Math.Max(1, ImageHost.ActualHeight);

            var rtb = new RenderTargetBitmap(pw, ph, 96.0 * pw / w, 96.0 * ph / h, PixelFormats.Pbgra32);
            rtb.Render(ImageHost);
            rtb.Freeze();

            BitmapSource result = rtb;
            if (rotation != 0)
            {
                var tb = new TransformedBitmap(rtb, new RotateTransform(rotation));
                tb.Freeze();
                result = tb;
            }
            return result;
        }
        finally
        {
            SelLayer.Visibility = prev;
            OcrLayer.Visibility = prevOcr;
        }
    }

    // WhatsApp'a gidecek dosya: çizim varsa işaretli kopya (geçici PNG), yoksa özgün dosya.
    string? GetSharePath()
    {
        var path = CurrentPath;
        if (path == null) return null;
        if (!HasAnnotations) return path;

        try
        {
            var src = RenderAnnotated();
            if (src == null) return path;

            var dir = Path.Combine(Path.GetTempPath(), "ResimGosterici");
            Directory.CreateDirectory(dir);
            var file = Path.Combine(dir, Path.GetFileNameWithoutExtension(path) + "-isaretli.png");

            var enc = new PngBitmapEncoder();
            enc.Frames.Add(BitmapFrame.Create(src));
            using (var fs = File.Create(file)) enc.Save(fs);
            return file;
        }
        catch
        {
            return path;
        }
    }
}
'@

$ocrCs = @'
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using Shapes = System.Windows.Shapes;

namespace ResimGosterici;

// ABC düğmesi: resimdeki yazıyı Windows'un yerleşik OCR motoruyla tanır.
// Fareyle bir ALAN çizilir; alandaki tüm kelimeler seçilir ve panoya kopyalanır.
public partial class MainWindow
{
    sealed class OcrWordBox
    {
        public string Text = "";
        public Rect Box;     // resim koordinatlarında (Overlay ile aynı birim)
        public int Line;
    }

    static readonly Brush OcrSelBrush = MakeBrush(Color.FromArgb(110, 30, 91, 255));
    static readonly Brush OcrHintBrush = MakeBrush(Color.FromArgb(90, 30, 91, 255));
    static readonly Brush OcrMarqueeFill = MakeBrush(Color.FromArgb(30, 30, 91, 255));
    static readonly Brush OcrMarqueeStroke = MakeBrush(Color.FromRgb(30, 91, 255));

    static Brush MakeBrush(Color c)
    {
        var b = new SolidColorBrush(c);
        b.Freeze();
        return b;
    }

    readonly Dictionary<string, List<OcrWordBox>> ocrCache = new(StringComparer.OrdinalIgnoreCase);
    List<OcrWordBox> ocrWords = new();
    HashSet<int> ocrSel = new();
    HashSet<int> ocrBase = new();
    Point ocrStart, ocrLast;
    List<Shapes.Rectangle> ocrRects = new();
    bool[] ocrDrawnSel = Array.Empty<bool>();
    Shapes.Rectangle? ocrMarqueeShape;
    bool ocrBusy;

    bool HasOcrSelection => ocrSel.Count > 0;

    // ------------------------------------------------------------------ Düğme / mod

    void Ocr_Click(object s, RoutedEventArgs e)
    {
        if (OcrBtn.IsChecked == true)
        {
            if (bitmap == null)
            {
                OcrBtn.IsChecked = false;
                return;
            }
            SetTool(ATool.OcrSelect);
            _ = RunOcrAsync();
        }
        else
        {
            SetTool(ATool.None);
        }
    }

    void SyncToolRadios(ATool t)
    {
        if (AnnotBar.Child is Panel panel)
        {
            foreach (var rb in panel.Children.OfType<RadioButton>())
                rb.IsChecked = rb.Tag is string name && name == t.ToString();
        }
    }

    // Başka bir resme geçildiğinde çağrılır.
    void OcrOnImageChanged()
    {
        ocrSel = new HashSet<int>();
        ocrWords = new List<OcrWordBox>();
        OcrLayer.Children.Clear();
        ocrRects = new List<Shapes.Rectangle>();
        ocrMarqueeShape = null;
        if (tool == ATool.OcrSelect && bitmap != null) _ = RunOcrAsync();
    }

    // ------------------------------------------------------------------ Metin tanıma

    async Task RunOcrAsync()
    {
        var path = CurrentPath;
        var bmp = bitmap;
        if (path == null || bmp == null || ocrBusy) return;

        ocrSel = new HashSet<int>();

        if (ocrCache.TryGetValue(path, out var cached))
        {
            ocrWords = cached;
            DrawOcrLayer();
            ShowToast(ocrWords.Count == 0
                ? "Bu resimde metin bulunamadı."
                : "Metin hazır: kopyalamak istediğiniz alanı fareyle çizin.");
            return;
        }

        ocrBusy = true;
        ShowToast("Resimdeki metin taranıyor...");
        try
        {
            var (words, note, noEngine) = await Task.Run(() => OcrRecognizeAsync(bmp));

            if (noEngine)
            {
                ShowToast("Bu bilgisayarda metin tanıma (OCR) dili kurulu değil. Ayarlar > Zaman ve dil > Dil ve bölge bölümünden bir dil ekleyin.");
                if (tool == ATool.OcrSelect) SetTool(ATool.None);
                return;
            }

            ocrCache[path] = words;
            if (CurrentPath == path)
            {
                ocrWords = words;
                DrawOcrLayer();
                if (words.Count == 0)
                    ShowToast("Bu resimde metin bulunamadı.");
                else
                    ShowToast((note.Length > 0 ? note + " " : "") + "Kopyalamak istediğiniz alanı fareyle çizin; alandaki tüm metin panoya kopyalanır.");
            }
        }
        catch (Exception ex)
        {
            ShowToast("Metin taranamadı: " + ex.Message);
        }
        finally
        {
            ocrBusy = false;
        }

        // Tarama sürerken başka resme geçildiyse yenisini tara
        if (tool == ATool.OcrSelect && CurrentPath != null && CurrentPath != path)
            await RunOcrAsync();
    }

    static Windows.Media.Ocr.OcrEngine? CreateOcrEngine(out string note)
    {
        note = "";
        try
        {
            var tr = new Windows.Globalization.Language("tr");
            if (Windows.Media.Ocr.OcrEngine.IsLanguageSupported(tr))
            {
                var e = Windows.Media.Ocr.OcrEngine.TryCreateFromLanguage(tr);
                if (e != null) return e;
            }
        }
        catch { }

        note = "Türkçe OCR dili kurulu değil, Türkçe karakterler hatalı olabilir.";
        try
        {
            var up = Windows.Media.Ocr.OcrEngine.TryCreateFromUserProfileLanguages();
            if (up != null) return up;
        }
        catch { }

        try
        {
            var en = new Windows.Globalization.Language("en-US");
            if (Windows.Media.Ocr.OcrEngine.IsLanguageSupported(en))
                return Windows.Media.Ocr.OcrEngine.TryCreateFromLanguage(en);
        }
        catch { }

        return null;
    }

    static async Task<(List<OcrWordBox> Words, string Note, bool NoEngine)> OcrRecognizeAsync(BitmapSource bmp)
    {
        var words = new List<OcrWordBox>();

        var engine = CreateOcrEngine(out var note);
        if (engine == null) return (words, "", true);

        // Çok büyük resimleri OCR motorunun sınırına küçült
        double maxDim = Windows.Media.Ocr.OcrEngine.MaxImageDimension;
        double f = Math.Min(1.0, maxDim / Math.Max(bmp.PixelWidth, bmp.PixelHeight));
        BitmapSource src = bmp;
        if (f < 1.0)
        {
            var tb = new TransformedBitmap(bmp, new ScaleTransform(f, f));
            tb.Freeze();
            src = tb;
        }
        int w = src.PixelWidth, h = src.PixelHeight;

        byte[] png;
        using (var ms = new MemoryStream())
        {
            var enc = new PngBitmapEncoder();
            enc.Frames.Add(BitmapFrame.Create(src));
            enc.Save(ms);
            png = ms.ToArray();
        }

        using var ras = new Windows.Storage.Streams.InMemoryRandomAccessStream();
        using (var dw = new Windows.Storage.Streams.DataWriter(ras))
        {
            dw.WriteBytes(png);
            await dw.StoreAsync();
            dw.DetachStream();
        }
        ras.Seek(0);

        var decoder = await Windows.Graphics.Imaging.BitmapDecoder.CreateAsync(ras);
        using var sb = await decoder.GetSoftwareBitmapAsync(
            Windows.Graphics.Imaging.BitmapPixelFormat.Bgra8,
            Windows.Graphics.Imaging.BitmapAlphaMode.Premultiplied);
        var result = await engine.RecognizeAsync(sb);

        double kx = bmp.Width / w, ky = bmp.Height / h;
        int lineNo = 0;
        foreach (var line in result.Lines)
        {
            foreach (var word in line.Words)
            {
                var r = word.BoundingRect;
                words.Add(new OcrWordBox
                {
                    Text = word.Text,
                    Line = lineNo,
                    Box = new Rect(r.X * kx, r.Y * ky, r.Width * kx, r.Height * ky)
                });
            }
            lineNo++;
        }
        return (words, note, false);
    }

    // ------------------------------------------------------------------ Alan seçimi

    int NearestWord(Point p, out double dist)
    {
        int best = -1;
        dist = double.MaxValue;
        for (int i = 0; i < ocrWords.Count; i++)
        {
            var b = ocrWords[i].Box;
            double dx = Math.Max(Math.Max(b.Left - p.X, 0), p.X - b.Right);
            double dy = Math.Max(Math.Max(b.Top - p.Y, 0), p.Y - b.Bottom);
            double d = Math.Sqrt(dx * dx + dy * dy);
            if (d < dist) { dist = d; best = i; }
        }
        return best;
    }

    void BeginOcrSelect(Point p)
    {
        if (ocrWords.Count == 0)
        {
            if (!ocrBusy) _ = RunOcrAsync();
            return;
        }

        // Ctrl veya Shift basılıysa mevcut seçime ekle, değilse yeni seçim başlat
        bool add = Keyboard.Modifiers.HasFlag(ModifierKeys.Control) || Keyboard.Modifiers.HasFlag(ModifierKeys.Shift);
        ocrBase = add ? new HashSet<int>(ocrSel) : new HashSet<int>();
        ocrSel = new HashSet<int>(ocrBase);
        ocrStart = ocrLast = p;

        double inv = 1 / Math.Max(zoom, 0.05);
        ocrMarqueeShape = new Shapes.Rectangle
        {
            Stroke = OcrMarqueeStroke,
            StrokeThickness = 1.5 * inv,
            StrokeDashArray = new DoubleCollection { 4, 3 },
            Fill = OcrMarqueeFill,
            IsHitTestVisible = false,
            Width = 0,
            Height = 0
        };
        Canvas.SetLeft(ocrMarqueeShape, p.X);
        Canvas.SetTop(ocrMarqueeShape, p.Y);
        OcrLayer.Children.Add(ocrMarqueeShape);

        drag = Drag.Ocr;
        UpdateOcrVisuals();
    }

    void UpdateOcrSelect(Point p)
    {
        ocrLast = p;
        var rect = new Rect(ocrStart, p);

        if (ocrMarqueeShape != null)
        {
            Canvas.SetLeft(ocrMarqueeShape, rect.X);
            Canvas.SetTop(ocrMarqueeShape, rect.Y);
            ocrMarqueeShape.Width = rect.Width;
            ocrMarqueeShape.Height = rect.Height;
        }

        // Alanla yeterince örtüşen (kelime alanının en az %35'i) tüm kelimeler seçilir
        var sel = new HashSet<int>(ocrBase);
        for (int i = 0; i < ocrWords.Count; i++)
        {
            var b = ocrWords[i].Box;
            var inter = Rect.Intersect(rect, b);
            if (inter.IsEmpty) continue;
            double area = b.Width * b.Height;
            if (area <= 0) continue;
            if (inter.Width * inter.Height / area >= 0.35) sel.Add(i);
        }
        ocrSel = sel;
        UpdateOcrVisuals();
    }

    void FinishOcrSelect()
    {
        if (ocrMarqueeShape != null)
        {
            OcrLayer.Children.Remove(ocrMarqueeShape);
            ocrMarqueeShape = null;
        }

        // Çok küçük sürükleme = tek tıklama: tıklanan kelimeyi seç
        double tiny = 4 / Math.Max(zoom, 0.05);
        if (Math.Abs(ocrLast.X - ocrStart.X) < tiny && Math.Abs(ocrLast.Y - ocrStart.Y) < tiny)
        {
            var sel = new HashSet<int>(ocrBase);
            int i = NearestWord(ocrStart, out var dist);
            if (i >= 0 && dist <= Math.Max(8, ocrWords[i].Box.Height * 0.6)) sel.Add(i);
            ocrSel = sel;
            UpdateOcrVisuals();
        }

        if (HasOcrSelection) CopyOcrText();
    }

    void SelectAllOcr()
    {
        if (ocrWords.Count == 0)
        {
            if (!ocrBusy) _ = RunOcrAsync();
            return;
        }
        ocrSel = new HashSet<int>(Enumerable.Range(0, ocrWords.Count));
        UpdateOcrVisuals();
        CopyOcrText();
    }

    void ClearOcrSelection()
    {
        ocrSel = new HashSet<int>();
        UpdateOcrVisuals();
    }

    // Tüm kelime kutularını yeniden kurar (yeni sonuç, yakınlaştırma, araç değişimi).
    void DrawOcrLayer()
    {
        OcrLayer.Children.Clear();
        ocrRects = new List<Shapes.Rectangle>();
        ocrMarqueeShape = null;
        if (tool != ATool.OcrSelect) return;

        double inv = 1 / Math.Max(zoom, 0.05);
        foreach (var wd in ocrWords)
        {
            var r = new Shapes.Rectangle
            {
                Width = wd.Box.Width + 2,
                Height = wd.Box.Height + 2,
                Stroke = OcrHintBrush,
                StrokeThickness = 1 * inv,
                IsHitTestVisible = false
            };
            Canvas.SetLeft(r, wd.Box.Left - 1);
            Canvas.SetTop(r, wd.Box.Top - 1);
            OcrLayer.Children.Add(r);
            ocrRects.Add(r);
        }
        ocrDrawnSel = new bool[ocrRects.Count];
        UpdateOcrVisuals();
    }

    // Yalnızca seçim durumu değişen kutuları günceller (sürükleme sırasında hızlı).
    void UpdateOcrVisuals()
    {
        for (int i = 0; i < ocrRects.Count && i < ocrDrawnSel.Length; i++)
        {
            bool sel = ocrSel.Contains(i);
            if (sel == ocrDrawnSel[i]) continue;
            ocrDrawnSel[i] = sel;
            ocrRects[i].Fill = sel ? OcrSelBrush : null;
            ocrRects[i].Stroke = sel ? null : OcrHintBrush;
        }
    }

    // ------------------------------------------------------------------ Kopyalama

    // Seçili kelimeleri satırlara ayırıp sıralar; hücreler arası boşluk büyükse TAB koyar
    // (tablo ekran görüntüleri Excel'e yapıştırıldığında sütunlara ayrılır).
    string GetSelectedText()
    {
        var items = ocrSel.Where(i => i >= 0 && i < ocrWords.Count).Select(i => ocrWords[i]).ToList();
        if (items.Count == 0) return "";

        double medH = items.Select(w => w.Box.Height).OrderBy(h => h).ElementAt(items.Count / 2);
        if (medH < 1) medH = 1;

        var sorted = items.OrderBy(w => w.Box.Top + w.Box.Height / 2).ToList();
        var rows = new List<List<OcrWordBox>>();
        foreach (var w in sorted)
        {
            double cy = w.Box.Top + w.Box.Height / 2;
            var row = rows.Count > 0 ? rows[rows.Count - 1] : null;
            if (row != null)
            {
                double rowCy = row.Average(x => x.Box.Top + x.Box.Height / 2);
                if (Math.Abs(cy - rowCy) <= medH * 0.6)
                {
                    row.Add(w);
                    continue;
                }
            }
            rows.Add(new List<OcrWordBox> { w });
        }

        var sb = new System.Text.StringBuilder();
        for (int r = 0; r < rows.Count; r++)
        {
            if (r > 0) sb.Append("\r\n");
            var row = rows[r].OrderBy(w => w.Box.Left).ToList();
            for (int i = 0; i < row.Count; i++)
            {
                if (i > 0)
                {
                    double gap = row[i].Box.Left - row[i - 1].Box.Right;
                    sb.Append(gap > medH * 1.5 ? "\t" : " ");
                }
                sb.Append(row[i].Text);
            }
        }
        return sb.ToString();
    }

    void CopyOcrText()
    {
        var text = GetSelectedText();
        if (text.Length == 0)
        {
            ShowToast("Önce kopyalanacak alanı fareyle çizin.");
            return;
        }

        int n = ocrSel.Count;
        if (SetClipboardTextNative(text))
            ShowToast(text.Length > 400 ? text.Substring(0, 400) + "…" : text, 3);
        else
            ShowToast("Panoya kopyalanamadı, tekrar deneyin.");
    }

    [System.Runtime.InteropServices.DllImport("user32.dll")] static extern bool OpenClipboard(IntPtr owner);
    [System.Runtime.InteropServices.DllImport("user32.dll")] static extern bool EmptyClipboard();
    [System.Runtime.InteropServices.DllImport("user32.dll")] static extern bool CloseClipboard();
    [System.Runtime.InteropServices.DllImport("user32.dll")] static extern IntPtr SetClipboardData(uint format, IntPtr data);
    [System.Runtime.InteropServices.DllImport("kernel32.dll")] static extern IntPtr GlobalAlloc(uint flags, UIntPtr bytes);
    [System.Runtime.InteropServices.DllImport("kernel32.dll")] static extern IntPtr GlobalLock(IntPtr mem);
    [System.Runtime.InteropServices.DllImport("kernel32.dll")] static extern bool GlobalUnlock(IntPtr mem);
    [System.Runtime.InteropServices.DllImport("kernel32.dll")] static extern IntPtr GlobalFree(IntPtr mem);

    bool SetClipboardTextNative(string text)
    {
        var owner = new System.Windows.Interop.WindowInteropHelper(this).Handle;
        for (int i = 0; i < 40; i++)
        {
            if (OpenClipboard(owner))
            {
                try
                {
                    EmptyClipboard();
                    IntPtr mem = GlobalAlloc(0x0002, (UIntPtr)(uint)((text.Length + 1) * 2));
                    if (mem == IntPtr.Zero) return false;
                    IntPtr p = GlobalLock(mem);
                    System.Runtime.InteropServices.Marshal.Copy(text.ToCharArray(), 0, p, text.Length);
                    System.Runtime.InteropServices.Marshal.WriteInt16(p, text.Length * 2, 0);
                    GlobalUnlock(mem);
                    if (SetClipboardData(13, mem) != IntPtr.Zero) return true; // CF_UNICODETEXT
                    GlobalFree(mem);
                    return false;
                }
                finally { CloseClipboard(); }
            }
            System.Threading.Thread.Sleep(50);
        }
        return false;
    }

    void Overlay_RightUp(object sender, MouseButtonEventArgs e)
    {
        if (tool != ATool.OcrSelect) return;

        var menu = new ContextMenu { PlacementTarget = Overlay };

        var copy = new MenuItem { Header = "Kopyala", IsEnabled = HasOcrSelection };
        copy.Click += (_, _) => CopyOcrText();

        var all = new MenuItem { Header = "Tümünü seç ve kopyala" };
        all.Click += (_, _) => SelectAllOcr();

        var clear = new MenuItem { Header = "Seçimi temizle", IsEnabled = HasOcrSelection };
        clear.Click += (_, _) => ClearOcrSelection();

        menu.Items.Add(copy);
        menu.Items.Add(all);
        menu.Items.Add(clear);
        menu.IsOpen = true;
        e.Handled = true;
    }
}
'@

$shotCs = @'
using System.IO;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using Shapes = System.Windows.Shapes;

namespace ResimGosterici;

// Fotoğraf makinası düğmesi: ekranı yakalar, alanı fareyle seçtirir,
// Resimler\Ekran Görüntüleri klasörüne kaydeder, panoya kopyalar ve resmi açar.
public partial class MainWindow
{
    [DllImport("user32.dll")] static extern int GetSystemMetrics(int index);
    [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr hWnd);
    [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr hWnd, IntPtr hDC);
    [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleDC(IntPtr hdc);
    [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleBitmap(IntPtr hdc, int w, int h);
    [DllImport("gdi32.dll")] static extern IntPtr SelectObject(IntPtr hdc, IntPtr obj);
    [DllImport("gdi32.dll")]
    static extern bool BitBlt(IntPtr dst, int x, int y, int w, int h, IntPtr src, int sx, int sy, uint rop);
    [DllImport("gdi32.dll")] static extern bool DeleteDC(IntPtr hdc);
    [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr obj);

    // Tüm ekranları (çoklu monitör dahil) tek resim olarak yakalar.
    static BitmapSource? CaptureVirtualScreen(out int vx, out int vy, out int vw, out int vh)
    {
        vx = GetSystemMetrics(76);   // SM_XVIRTUALSCREEN
        vy = GetSystemMetrics(77);   // SM_YVIRTUALSCREEN
        vw = GetSystemMetrics(78);   // SM_CXVIRTUALSCREEN
        vh = GetSystemMetrics(79);   // SM_CYVIRTUALSCREEN
        if (vw <= 0 || vh <= 0) return null;

        IntPtr screen = GetDC(IntPtr.Zero);
        IntPtr mem = CreateCompatibleDC(screen);
        IntPtr bmp = CreateCompatibleBitmap(screen, vw, vh);
        IntPtr old = SelectObject(mem, bmp);
        try
        {
            // SRCCOPY | CAPTUREBLT: katmanlı pencereler de yakalanır
            if (!BitBlt(mem, 0, 0, vw, vh, screen, vx, vy, 0x00CC0020 | 0x40000000)) return null;
            SelectObject(mem, old);

            var src = System.Windows.Interop.Imaging.CreateBitmapSourceFromHBitmap(
                bmp, IntPtr.Zero, Int32Rect.Empty, BitmapSizeOptions.FromEmptyOptions());
            var conv = new FormatConvertedBitmap(src, PixelFormats.Bgr24, null, 0);
            conv.Freeze();
            return conv;
        }
        finally
        {
            DeleteObject(bmp);
            DeleteDC(mem);
            ReleaseDC(IntPtr.Zero, screen);
        }
    }

    // Kamera düğmesi: açık resmin ekrandaki görünümünün (çizimler ve yazılar dahil)
    // ekran görüntüsünü alıp MASAÜSTÜNE kaydeder. Shift+tık: ekrandan alan seçme.
    void Shot_Click(object s, RoutedEventArgs e)
    {
        if (Keyboard.Modifiers.HasFlag(ModifierKeys.Shift))
        {
            _ = RegionShotAsync();
            return;
        }

        if (bitmap == null || CurrentPath == null)
        {
            ShowToast("Önce bir resim açın.");
            return;
        }

        CommitText();
        try
        {
            var shot = RenderDisplayedImage();
            if (shot == null)
            {
                ShowToast("Ekran görüntüsü alınamadı.");
                return;
            }

            var desktop = Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory);
            var name = Path.GetFileNameWithoutExtension(CurrentPath) + "_ekran_goruntusu_"
                       + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".png";
            var file = Path.Combine(desktop, name);

            var enc = new PngBitmapEncoder();
            enc.Frames.Add(BitmapFrame.Create(shot));
            using (var fs = File.Create(file)) enc.Save(fs);

            try { Clipboard.SetImage(shot); } catch { }
            ShowToast("Ekran görüntüsü masaüstüne kaydedildi: " + name);
        }
        catch (Exception ex)
        {
            ShowToast("Ekran görüntüsü kaydedilemedi: " + ex.Message);
        }
    }

    // Resim alanını ekrandaki gibi (yakınlaştırma, döndürme, çizimler dahil) görüntüye çevirir;
    // resmin dışındaki boş zemin kırpılır.
    BitmapSource? RenderDisplayedImage()
    {
        var prevSel = SelLayer.Visibility;
        var prevOcr = OcrLayer.Visibility;
        var prevToast = Toast.Visibility;
        var prevH = Scroller.HorizontalScrollBarVisibility;
        var prevV = Scroller.VerticalScrollBarVisibility;

        SelLayer.Visibility = Visibility.Collapsed;
        OcrLayer.Visibility = Visibility.Collapsed;
        Toast.Visibility = Visibility.Collapsed;
        Scroller.HorizontalScrollBarVisibility = ScrollBarVisibility.Hidden;
        Scroller.VerticalScrollBarVisibility = ScrollBarVisibility.Hidden;
        try
        {
            ViewArea.UpdateLayout();
            var dpi = VisualTreeHelper.GetDpi(ViewArea);
            double vw = ViewArea.ActualWidth, vh = ViewArea.ActualHeight;
            int pw = (int)Math.Round(vw * dpi.DpiScaleX), ph = (int)Math.Round(vh * dpi.DpiScaleY);
            if (pw <= 0 || ph <= 0) return null;

            var rtb = new RenderTargetBitmap(pw, ph, 96.0 * dpi.DpiScaleX, 96.0 * dpi.DpiScaleY, PixelFormats.Pbgra32);
            rtb.Render(ViewArea);
            rtb.Freeze();

            // Resmin ekranda kapladığı alan
            var imgRect = Zoomer.TransformToAncestor(ViewArea)
                                .TransformBounds(new Rect(0, 0, Zoomer.ActualWidth, Zoomer.ActualHeight));
            imgRect.Intersect(new Rect(0, 0, vw, vh));
            if (imgRect.IsEmpty || imgRect.Width < 1 || imgRect.Height < 1) return rtb;

            int x = Math.Clamp((int)Math.Floor(imgRect.X * dpi.DpiScaleX), 0, pw - 1);
            int y = Math.Clamp((int)Math.Floor(imgRect.Y * dpi.DpiScaleY), 0, ph - 1);
            int w = Math.Min((int)Math.Ceiling(imgRect.Width * dpi.DpiScaleX), pw - x);
            int h = Math.Min((int)Math.Ceiling(imgRect.Height * dpi.DpiScaleY), ph - y);
            if (w < 1 || h < 1) return rtb;

            var crop = new CroppedBitmap(rtb, new Int32Rect(x, y, w, h));
            crop.Freeze();
            return crop;
        }
        finally
        {
            SelLayer.Visibility = prevSel;
            OcrLayer.Visibility = prevOcr;
            Toast.Visibility = prevToast;
            Scroller.HorizontalScrollBarVisibility = prevH;
            Scroller.VerticalScrollBarVisibility = prevV;
        }
    }

    // Eski davranış: tüm ekranı dondurup fareyle alan seçtirir (Shift+tık).
    async Task RegionShotAsync()
    {
        CommitText();
        var prev = WindowState;
        var dpi = VisualTreeHelper.GetDpi(this);

        // Program penceresi ekran görüntüsüne girmesin
        WindowState = WindowState.Minimized;
        await Task.Delay(450);

        BitmapSource? full = null;
        int vx = 0, vy = 0, vw = 0, vh = 0;
        try { full = CaptureVirtualScreen(out vx, out vy, out vw, out vh); }
        catch { }

        if (full == null)
        {
            WindowState = prev == WindowState.Minimized ? WindowState.Normal : prev;
            Activate();
            ShowToast("Ekran görüntüsü alınamadı.");
            return;
        }

        var shot = new ShotWindow(full, vx / dpi.DpiScaleX, vy / dpi.DpiScaleY, vw / dpi.DpiScaleX, vh / dpi.DpiScaleY);
        shot.ShowDialog();
        var rect = shot.Result;

        WindowState = prev == WindowState.Minimized ? WindowState.Normal : prev;
        Activate();
        if (rect == null) return;

        try
        {
            var crop = new CroppedBitmap(full, rect.Value);
            crop.Freeze();

            var dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyPictures), "Ekran Görüntüleri");
            Directory.CreateDirectory(dir);
            var file = Path.Combine(dir, "Ekran_Goruntusu_" + DateTime.Now.ToString("yyyy-MM-dd_HH-mm-ss") + ".png");

            var enc = new PngBitmapEncoder();
            enc.Frames.Add(BitmapFrame.Create(crop));
            using (var fs = File.Create(file)) enc.Save(fs);

            try { Clipboard.SetImage(crop); } catch { }

            OpenPath(file);
            ShowToast("Ekran görüntüsü kaydedildi ve panoya kopyalandı: " + file);
        }
        catch (Exception ex)
        {
            ShowToast("Ekran görüntüsü kaydedilemedi: " + ex.Message);
        }
    }
}

// Ekranı donduran, alanı fareyle seçtiren tam ekran pencere.
sealed class ShotWindow : Window
{
    readonly BitmapSource full;
    readonly double wd, ht;
    readonly Shapes.Path dim = new() { IsHitTestVisible = false };
    readonly Shapes.Rectangle frame = new() { IsHitTestVisible = false, Visibility = Visibility.Collapsed };
    Point start;
    bool dragging;
    Rect? sel;

    public Int32Rect? Result { get; private set; }

    public ShotWindow(BitmapSource full, double left, double top, double width, double height)
    {
        this.full = full;
        wd = width;
        ht = height;

        WindowStyle = WindowStyle.None;
        ResizeMode = ResizeMode.NoResize;
        Topmost = true;
        ShowInTaskbar = false;
        WindowStartupLocation = WindowStartupLocation.Manual;
        Left = left;
        Top = top;
        Width = width;
        Height = height;
        Cursor = Cursors.Cross;
        Background = Brushes.Black;

        var grid = new Grid();
        grid.Children.Add(new Image { Source = full, Stretch = Stretch.Fill });

        var canvas = new Canvas();
        dim.Fill = new SolidColorBrush(Color.FromArgb(140, 0, 0, 0));
        frame.Stroke = new SolidColorBrush(Color.FromRgb(30, 91, 255));
        frame.StrokeThickness = 2;
        canvas.Children.Add(dim);
        canvas.Children.Add(frame);
        grid.Children.Add(canvas);

        var hint = new Border
        {
            Background = new SolidColorBrush(Color.FromArgb(220, 20, 28, 45)),
            CornerRadius = new CornerRadius(8),
            Padding = new Thickness(16, 9, 16, 9),
            Margin = new Thickness(0, 24, 0, 0),
            HorizontalAlignment = HorizontalAlignment.Center,
            VerticalAlignment = VerticalAlignment.Top,
            IsHitTestVisible = false,
            Child = new TextBlock
            {
                Text = "Yakalanacak alanı fareyle seçin   •   Tüm ekran: Enter veya çift tık   •   İptal: Esc",
                Foreground = Brushes.White,
                FontSize = 14
            }
        };
        grid.Children.Add(hint);

        Content = grid;
        SetDim(null);

        MouseLeftButtonDown += OnDown;
        MouseMove += OnMove;
        MouseLeftButtonUp += OnUp;
        KeyDown += OnKey;
        Loaded += (_, _) => { Activate(); Focus(); };
    }

    void SetDim(Rect? r)
    {
        var all = new RectangleGeometry(new Rect(0, 0, wd, ht));
        if (r == null || r.Value.Width <= 0 || r.Value.Height <= 0)
            dim.Data = all;
        else
            dim.Data = new CombinedGeometry(GeometryCombineMode.Exclude, all, new RectangleGeometry(r.Value));
    }

    void OnDown(object sender, MouseButtonEventArgs e)
    {
        if (e.ClickCount == 2)
        {
            FullScreenResult();
            return;
        }
        start = e.GetPosition(this);
        dragging = true;
        sel = null;
        frame.Visibility = Visibility.Visible;
        CaptureMouse();
    }

    void OnMove(object sender, MouseEventArgs e)
    {
        if (!dragging) return;
        var r = new Rect(start, e.GetPosition(this));
        sel = r;
        Canvas.SetLeft(frame, r.X);
        Canvas.SetTop(frame, r.Y);
        frame.Width = r.Width;
        frame.Height = r.Height;
        SetDim(r);
    }

    void OnUp(object sender, MouseButtonEventArgs e)
    {
        if (!dragging) return;
        dragging = false;
        ReleaseMouseCapture();

        if (sel.HasValue && sel.Value.Width >= 5 && sel.Value.Height >= 5)
        {
            var r = sel.Value;
            double sx = full.PixelWidth / wd, sy = full.PixelHeight / ht;
            int x = Math.Clamp((int)Math.Round(r.X * sx), 0, full.PixelWidth - 1);
            int y = Math.Clamp((int)Math.Round(r.Y * sy), 0, full.PixelHeight - 1);
            int w = Math.Min((int)Math.Round(r.Width * sx), full.PixelWidth - x);
            int h = Math.Min((int)Math.Round(r.Height * sy), full.PixelHeight - y);
            if (w > 0 && h > 0)
            {
                Result = new Int32Rect(x, y, w, h);
                Close();
                return;
            }
        }

        // Çok küçük seçim: iptal edip yeniden seçtir
        sel = null;
        frame.Visibility = Visibility.Collapsed;
        SetDim(null);
    }

    void OnKey(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Escape)
        {
            Close();
        }
        else if (e.Key == Key.Enter || e.Key == Key.Space)
        {
            FullScreenResult();
        }
    }

    void FullScreenResult()
    {
        Result = new Int32Rect(0, 0, full.PixelWidth, full.PixelHeight);
        Close();
    }
}
'@

$translateCs = @'
using System.Globalization;
using System.Net.Http;
using System.Text;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;

namespace ResimGosterici;

// Çeviri düğmesi: ABC ile seçilen metnin dilini algılar, Türkçeye çevirip açılır pencerede gösterir.
public partial class MainWindow
{
    static readonly HttpClient translateHttp = new() { Timeout = TimeSpan.FromSeconds(15) };

    void Translate_Click(object s, RoutedEventArgs e)
    {
        var text = GetSelectedText().Trim();
        if (text.Length == 0)
        {
            ShowToast("Önce ABC düğmesiyle resimde çevrilecek metni seçin.");
            return;
        }
        ShowTranslateWindow(text);
    }

    static string LanguageName(string code)
    {
        try { return CultureInfo.GetCultureInfo(code).DisplayName; }
        catch { return code; }
    }

    async Task<(string translated, string lang)> TranslateToTurkishAsync(string text)
    {
        var body = new FormUrlEncodedContent(new Dictionary<string, string> { ["q"] = text });
        using var resp = await translateHttp.PostAsync(
            "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=tr&dt=t", body);
        resp.EnsureSuccessStatusCode();
        using var doc = JsonDocument.Parse(await resp.Content.ReadAsStringAsync());
        var root = doc.RootElement;
        var sb = new StringBuilder();
        foreach (var part in root[0].EnumerateArray())
            if (part.ValueKind == JsonValueKind.Array && part.GetArrayLength() > 0 && part[0].ValueKind == JsonValueKind.String)
                sb.Append(part[0].GetString());
        var lang = root.GetArrayLength() > 2 && root[2].ValueKind == JsonValueKind.String ? root[2].GetString() ?? "" : "";
        return (sb.ToString(), lang);
    }

    void ShowTranslateWindow(string text)
    {
        var win = new Window
        {
            Title = "Çeviri",
            Owner = this,
            WindowStartupLocation = WindowStartupLocation.CenterOwner,
            Width = 520,
            Height = 420,
            MinWidth = 380,
            MinHeight = 300,
            Background = new SolidColorBrush(Color.FromRgb(0xF4, 0xF7, 0xFB)),
            FontFamily = new FontFamily("Segoe UI")
        };

        var grid = new Grid { Margin = new Thickness(16) };
        grid.RowDefinitions.Add(new RowDefinition { Height = GridLength.Auto });
        grid.RowDefinitions.Add(new RowDefinition { Height = new GridLength(1, GridUnitType.Star) });
        grid.RowDefinitions.Add(new RowDefinition { Height = new GridLength(2, GridUnitType.Star) });
        grid.RowDefinitions.Add(new RowDefinition { Height = GridLength.Auto });

        var header = new TextBlock
        {
            Text = "Dil algılanıyor...",
            FontSize = 14,
            FontWeight = FontWeights.SemiBold,
            Foreground = new SolidColorBrush(Color.FromRgb(0x1E, 0x29, 0x3B)),
            Margin = new Thickness(0, 0, 0, 10)
        };
        Grid.SetRow(header, 0);

        TextBox MakeBox(string t, double size, Brush fg) => new()
        {
            Text = t,
            IsReadOnly = true,
            TextWrapping = TextWrapping.Wrap,
            VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
            FontSize = size,
            Foreground = fg,
            Padding = new Thickness(8),
            Margin = new Thickness(0, 0, 0, 10),
            BorderBrush = new SolidColorBrush(Color.FromRgb(0xC5, 0xD2, 0xE2))
        };

        var original = MakeBox(text, 12.5, new SolidColorBrush(Color.FromRgb(0x52, 0x62, 0x7A)));
        var result = MakeBox("Çevriliyor...", 15, new SolidColorBrush(Color.FromRgb(0x1E, 0x29, 0x3B)));
        Grid.SetRow(original, 1);
        Grid.SetRow(result, 2);

        var copyBtn = new Button { Content = "Çeviriyi kopyala", Padding = new Thickness(14, 6, 14, 6), Margin = new Thickness(0, 0, 8, 0), IsEnabled = false };
        var closeBtn = new Button { Content = "Kapat", Padding = new Thickness(14, 6, 14, 6), IsCancel = true };
        var buttons = new StackPanel { Orientation = Orientation.Horizontal, HorizontalAlignment = HorizontalAlignment.Right };
        buttons.Children.Add(copyBtn);
        buttons.Children.Add(closeBtn);
        Grid.SetRow(buttons, 3);

        copyBtn.Click += (_, _) =>
        {
            if (SetClipboardTextNative(result.Text)) copyBtn.Content = "Kopyalandı";
        };
        closeBtn.Click += (_, _) => win.Close();

        grid.Children.Add(header);
        grid.Children.Add(original);
        grid.Children.Add(result);
        grid.Children.Add(buttons);
        win.Content = grid;
        win.Show();

        _ = FillAsync();

        async Task FillAsync()
        {
            try
            {
                var (translated, lang) = await TranslateToTurkishAsync(text);
                var name = lang.Length > 0 ? LanguageName(lang) : "bilinmeyen dil";
                if (lang.StartsWith("tr", StringComparison.OrdinalIgnoreCase))
                {
                    header.Text = "Algılanan dil: Türkçe (zaten Türkçe)";
                    result.Text = text;
                }
                else
                {
                    header.Text = "Algılanan dil: " + name + "  →  Türkçe";
                    result.Text = translated;
                }
                copyBtn.IsEnabled = true;
            }
            catch (Exception ex)
            {
                header.Text = "Çeviri yapılamadı";
                result.Text = "İnternet bağlantısını kontrol edip tekrar deneyin.\n\n(" + ex.Message + ")";
            }
        }
    }
}
'@

$transB64 = @'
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
'@

$ocrB64 = @'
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
'@

$iconB64 = @'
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
'@

$shotB64 = @'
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
'@

$afterPs = @'
param([switch]$InstallOcr)
if ($InstallOcr) {
    try { Get-WindowsCapability -Online -Name 'Language.OCR~~~tr-TR*' | Where-Object { $_.State -ne 'Installed' } | ForEach-Object { Add-WindowsCapability -Online -Name $_.Name } } catch { }
}
'@

$uninstallPs = @'
$ErrorActionPreference = 'SilentlyContinue'
$mine = '{8F3B6C2E-5A91-4D7B-9C1E-2B7A4E6D9F10}'
$bkPath = 'HKLM:\SOFTWARE\ResimGosterici\ThumbBackup'
$bk = Get-Item -LiteralPath $bkPath
if ($bk) {
    foreach ($key in $bk.GetValueNames()) {
        if ((Get-ItemProperty -LiteralPath $key).'(default)' -ne $mine) { continue }
        $old = [string]$bk.GetValue($key)
        if ($old) { Set-ItemProperty -LiteralPath $key -Name '(default)' -Value $old }
        else { Remove-Item -LiteralPath $key -Recurse -Force }
    }
}
Remove-Item -LiteralPath "HKLM:\SOFTWARE\Classes\CLSID\$mine" -Recurse -Force
Remove-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Approved' -Name $mine
'@

$uninstall = @'
@echo off
net session >nul 2>&1
if %errorlevel% neq 0 powershell -NoProfile -WindowStyle Hidden -Command "Start-Process -FilePath '%~f0' -Verb RunAs -WindowStyle Hidden" & exit /b
taskkill /f /im ResimGosterici.exe >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0Kaldir.ps1"
powershell -NoProfile -Command "$n='Resim G'+[char]0xF6+'sterici'; Remove-Item (Join-Path $env:ProgramData ('Microsoft\Windows\Start Menu\Programs\'+$n+'.lnk')) -ErrorAction SilentlyContinue; Remove-Item (Join-Path $env:PUBLIC ('Desktop\'+$n+'.lnk')) -ErrorAction SilentlyContinue; Remove-ItemProperty -Path HKLM:\SOFTWARE\RegisteredApplications -Name $n -ErrorAction SilentlyContinue"
for %%E in (.jpg .jpeg .jpe .jfif .png .bmp .dib .gif .tif .tiff .ico .jxr .wdp) do reg delete "HKLM\SOFTWARE\Classes\%%E\OpenWithProgids" /v ResimGosterici.Image /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\ResimGosterici.Image" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\WinResGorterici.Image" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\ResimGoruntuleyici.Image" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\Applications\ResimGosterici.exe" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\ResimGosterici" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\ResimGosterici" /f >nul 2>&1
cd /d "%TEMP%"
rmdir /s /q "%~dp0."
'@

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# ---------------- Kurulum penceresi ----------------
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Resim Gösterici Kurulumu'
$form.FormBorderStyle = 'None'
$form.StartPosition = 'CenterScreen'
$form.ClientSize = New-Object System.Drawing.Size(460, 175)
$form.BackColor = [System.Drawing.Color]::FromArgb(45, 108, 223)
$form.Padding = New-Object System.Windows.Forms.Padding(2)
$form.TopMost = $true

$panel = New-Object System.Windows.Forms.Panel
$panel.Dock = 'Fill'
$panel.BackColor = [System.Drawing.Color]::White
$form.Controls.Add($panel)

$title = New-Object System.Windows.Forms.Label
$title.Text = 'Resim Gösterici V30'
$title.Font = New-Object System.Drawing.Font('Segoe UI', 15, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(30, 41, 59)
$title.Location = New-Object System.Drawing.Point(24, 18)
$title.AutoSize = $true

$status = New-Object System.Windows.Forms.Label
$status.Text = 'Kurulum hazırlanıyor...'
$status.Font = New-Object System.Drawing.Font('Segoe UI', 10)
$status.ForeColor = [System.Drawing.Color]::FromArgb(82, 98, 122)
$status.Location = New-Object System.Drawing.Point(24, 60)
$status.Size = New-Object System.Drawing.Size(412, 24)

$bar = New-Object System.Windows.Forms.ProgressBar
$bar.Minimum = 0
$bar.Maximum = 100
$bar.Style = 'Continuous'
$bar.Location = New-Object System.Drawing.Point(24, 98)
$bar.Size = New-Object System.Drawing.Size(412, 22)

$pct = New-Object System.Windows.Forms.Label
$pct.Text = '%0'
$pct.Font = New-Object System.Drawing.Font('Segoe UI', 11, [System.Drawing.FontStyle]::Bold)
$pct.ForeColor = [System.Drawing.Color]::FromArgb(45, 108, 223)
$pct.Location = New-Object System.Drawing.Point(24, 130)
$pct.Size = New-Object System.Drawing.Size(120, 26)

$closeBtn = New-Object System.Windows.Forms.Button
$closeBtn.Text = 'Kapat'
$closeBtn.Size = New-Object System.Drawing.Size(86, 30)
$closeBtn.Location = New-Object System.Drawing.Point(350, 130)
$closeBtn.Visible = $false
$closeBtn.Add_Click({ $form.Close() })

$panel.Controls.AddRange(@($title, $status, $bar, $pct, $closeBtn))

function Set-Progress($p, $text) {
    $v = [int][Math]::Min(100, [Math]::Max(0, $p))
    $bar.Value = $v
    $pct.Text = '%' + $v
    if ($text) { $status.Text = $text; $script:timing.Add(('{0,6:N1} sn  %{1,-3} {2}' -f $script:clock.Elapsed.TotalSeconds, $v, $text)) }
    [System.Windows.Forms.Application]::DoEvents()
}

function Wait-Proc($proc, $from, $to, $tau) {
    $null = $proc.Handle
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while (-not $proc.HasExited) {
        $frac = 1 - [Math]::Exp(-$sw.Elapsed.TotalSeconds / $tau)
        Set-Progress ($from + ($to - $from) * $frac) $null
        Start-Sleep -Milliseconds 100
    }
    Set-Progress $to $null
}

function Wait-ProcLimit($proc, $from, $to, $tau, $limitSec) {
    $null = $proc.Handle
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while (-not $proc.HasExited) {
        if ($sw.Elapsed.TotalSeconds -gt $limitSec) { try { $proc.Kill() } catch { }; break }
        $frac = 1 - [Math]::Exp(-$sw.Elapsed.TotalSeconds / $tau)
        Set-Progress ($from + ($to - $from) * $frac) $null
        Start-Sleep -Milliseconds 100
    }
    Set-Progress $to $null
}

function Pump-Wait($ms) {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    while ($sw.ElapsedMilliseconds -lt $ms) {
        [System.Windows.Forms.Application]::DoEvents()
        Start-Sleep -Milliseconds 30
    }
}

# Kayit anahtarini yalnizca yoksa olusturur (var olan degerlere dokunmaz)
function New-Key($path) {
    if (-not (Test-Path -LiteralPath $path)) { New-Item -Path $path -Force | Out-Null }
}

# Belirtilen sinif anahtarina kucuk resim saglayicisini baglar, onceki degeri yedekler
function Set-ThumbKey($key) {
    $tk = "$key\ShellEx\{e357fccd-a995-4576-b01f-234630154e96}"
    $old = ''
    if (Test-Path -LiteralPath $tk) { $old = [string](Get-ItemProperty -LiteralPath $tk).'(default)' }
    if ($old -eq $script:thumbClsid) { return }
    New-Key 'HKLM:\SOFTWARE\ResimGosterici\ThumbBackup'
    $bk = Get-Item -LiteralPath 'HKLM:\SOFTWARE\ResimGosterici\ThumbBackup'
    if ($bk.GetValueNames() -notcontains $tk) {
        New-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\ResimGosterici\ThumbBackup' -Name $tk -Value $old -PropertyType String -Force | Out-Null
    }
    New-Key $tk
    Set-ItemProperty -LiteralPath $tk -Name '(default)' -Value $script:thumbClsid
}

# Windows'un korudugu (TrustedInstaller) anahtarlarda ayni ayar kullanicinin kendi kaydina yazilir
function Get-UserKeys($key) {
    if ($key -notlike 'HKLM:\SOFTWARE\Classes\*') { return @() }
    $rel = $key.Substring('HKLM:\SOFTWARE\Classes\'.Length)
    return @(Get-UserHives | ForEach-Object { "$_\Software\Classes\$rel" })
}

function Set-Thumb($key) {
    try { Set-ThumbKey $key }
    catch {
        foreach ($uk in (Get-UserKeys $key)) { try { Set-ThumbKey $uk } catch { } }
    }
}

function Set-OverlayKey($key) {
    New-Key $key
    New-ItemProperty -LiteralPath $key -Name 'TypeOverlay' -Value '' -PropertyType String -Force | Out-Null
}

# Kucuk resmin kosesine program simgesi bindirilmesin
function Set-NoOverlay($key) {
    try { Set-OverlayKey $key }
    catch {
        foreach ($uk in (Get-UserKeys $key)) { try { Set-OverlayKey $uk } catch { } }
    }
}

function Register-ThumbProvider($dll) {
    $id = $script:thumbClsid
    $k = "HKLM:\SOFTWARE\Classes\CLSID\$id"
    New-Key "$k\InprocServer32"
    Set-ItemProperty -LiteralPath $k -Name '(default)' -Value 'Resim Gosterici Kucuk Resim'
    $ip = "$k\InprocServer32"
    $asm = [Reflection.AssemblyName]::GetAssemblyName($dll).FullName
    Set-ItemProperty -LiteralPath $ip -Name '(default)' -Value 'mscoree.dll'
    Set-ItemProperty -LiteralPath $ip -Name 'ThreadingModel' -Value 'Both'
    Set-ItemProperty -LiteralPath $ip -Name 'Class' -Value 'ResimGostericiThumb.ThumbnailProvider'
    Set-ItemProperty -LiteralPath $ip -Name 'Assembly' -Value $asm
    Set-ItemProperty -LiteralPath $ip -Name 'RuntimeVersion' -Value 'v4.0.30319'
    Set-ItemProperty -LiteralPath $ip -Name 'CodeBase' -Value (([Uri]$dll).AbsoluteUri)
    $ap = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Shell Extensions\Approved'
    New-Key $ap
    New-ItemProperty -LiteralPath $ap -Name $id -Value 'Resim Gosterici Kucuk Resim' -PropertyType String -Force | Out-Null
}

# Onceki surumlerin sildigi olabilecek Windows kayitlarini geri ekler
function Repair-Registrations {
    $ra = 'HKLM:\SOFTWARE\RegisteredApplications'
    New-Key $ra
    $item = Get-Item -LiteralPath $ra
    $known = @($item.GetValueNames() | ForEach-Object { ([string]$item.GetValue($_)).ToLower() })
    $found = @()
    foreach ($pat in 'HKLM:\SOFTWARE\Clients\*\*\Capabilities','HKLM:\SOFTWARE\*\Capabilities','HKLM:\SOFTWARE\*\*\Capabilities','HKLM:\SOFTWARE\Microsoft\Windows Photo Viewer\Capabilities') {
        $found += @(Get-Item -Path $pat -ErrorAction SilentlyContinue)
    }
    foreach ($c in $found) {
        $rel = $c.Name -replace '^HKEY_LOCAL_MACHINE\\', ''
        if ($known -contains $rel.ToLower()) { continue }
        if ($rel -match 'ResimGosterici|ResimGoruntuleyici|WinResGorterici|WOW6432Node') { continue }
        $name = Split-Path (Split-Path $rel -Parent) -Leaf
        if ($item.GetValueNames() -contains $name) { continue }
        New-ItemProperty -LiteralPath $ra -Name $name -Value $rel -PropertyType String -Force | Out-Null
        $known += $rel.ToLower()
    }
    $map = @{ '.jpg'='jpegfile'; '.jpeg'='jpegfile'; '.jpe'='jpegfile'; '.jfif'='pjpegfile'; '.png'='pngfile'; '.bmp'='Paint.Picture'; '.gif'='giffile'; '.tif'='TIFImage.Document'; '.tiff'='TIFImage.Document'; '.ico'='icofile' }
    foreach ($e in $map.Keys) {
        if (-not (Test-Path -LiteralPath ('HKLM:\SOFTWARE\Classes\' + $map[$e]))) { continue }
        $owp = "HKLM:\SOFTWARE\Classes\$e\OpenWithProgids"
        New-Key $owp
        New-ItemProperty -LiteralPath $owp -Name $map[$e] -Value '' -PropertyType String -Force | Out-Null
    }
}

# Oturum acmis kullanicilarin ayarlari (yonetici hesabi farkli olsa da dogru kullanici)
function Get-UserHives {
    if ($script:hiveCache) { return $script:hiveCache }
    $script:hiveCache = @(Get-ChildItem 'Registry::HKEY_USERS' -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-(5-21|12-1)-[\d-]+$' } | ForEach-Object { 'Registry::HKEY_USERS\' + $_.PSChildName })
    return $script:hiveCache
}

# Resim dosyaları için ProgId kaydı: açma komutu, standart resim simgesi (LOGO DEĞİL) ve küçük resim sağlayıcısı
function Register-ImageProgId($id) {
    $k = "HKLM:\SOFTWARE\Classes\$id"
    $typeIcon = (Join-Path $env:SystemRoot 'System32\imageres.dll') + ',-72'
    New-Key "$k\shell\open\command"
    New-Key "$k\DefaultIcon"
    Set-ItemProperty -Path $k -Name '(default)' -Value 'Resim Gösterici Resim Dosyasi'
    Set-ItemProperty -Path $k -Name 'PerceivedType' -Value 'image'
    New-ItemProperty -Path $k -Name 'ImageOptionFlags' -Value 1 -PropertyType DWord -Force | Out-Null
    Set-ItemProperty -Path "$k\DefaultIcon" -Name '(default)' -Value $typeIcon
    Set-ItemProperty -Path "$k\shell\open\command" -Name '(default)' -Value $cmdValue
}

# Önceki adlarla kurulmuş eski sürümleri tamamen kaldırır.
function Remove-OldInstalls {
    $oldExts = '.jpg','.jpeg','.jpe','.jfif','.png','.bmp','.dib','.gif','.tif','.tiff','.ico','.jxr','.wdp'
    foreach ($n in 'WinResGorterici','ResimGoruntuleyici') {
        Get-Process $n -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        $dir = Join-Path $env:ProgramFiles $n
        if (Test-Path $dir) { Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue }
        $keys = @(
            "HKLM:\SOFTWARE\Classes\Applications\$n.exe",
            "HKLM:\SOFTWARE\Classes\$n.Image",
            "HKLM:\SOFTWARE\$n",
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$n"
        )
        foreach ($k in $keys) {
            if (Test-Path $k) { Remove-Item $k -Recurse -Force -ErrorAction SilentlyContinue }
        }
        foreach ($e in $oldExts) {
            $owp = "HKLM:\SOFTWARE\Classes\$e\OpenWithProgids"
            if (Test-Path $owp) { Remove-ItemProperty -Path $owp -Name "$n.Image" -ErrorAction SilentlyContinue }
        }
    }
    $ra = 'HKLM:\SOFTWARE\RegisteredApplications'
    $oldNames = @(('WinResG' + [char]0xF6 + 'rterici'), 'Resim Goruntuleyici')
    foreach ($nm in $oldNames) {
        if (Test-Path $ra) { Remove-ItemProperty -Path $ra -Name $nm -ErrorAction SilentlyContinue }
        $lnk = $nm + '.lnk'
        Remove-Item (Join-Path $env:ProgramData ('Microsoft\Windows\Start Menu\Programs\' + $lnk)) -Force -ErrorAction SilentlyContinue
        Remove-Item (Join-Path $env:PUBLIC ('Desktop\' + $lnk)) -Force -ErrorAction SilentlyContinue
    }
}

function Get-BuildErrors {
    $lines = @()
    foreach ($f in @($buildOut, $buildErr)) {
        if (Test-Path $f) { $lines += @(Get-Content $f -ErrorAction SilentlyContinue) }
    }
    $errs = @($lines | Where-Object { $_ -match 'error [A-Za-z]+\d+' } | ForEach-Object { ($_ -replace '\s*\[[^\]]*\]\s*$', '') -replace '^.*\\', '' } | Select-Object -Unique -First 8)
    if ($errs.Count -eq 0 -and $lines.Count -gt 0) { $errs = @($lines | Select-Object -Last 12) }
    return $errs
}

function Get-DotnetInfo {
    $paths = @()
    $paths += (Join-Path $env:ProgramFiles 'dotnet\dotnet.exe')
    try {
        $loc = (Get-ItemProperty 'HKLM:\SOFTWARE\dotnet\Setup\InstalledVersions\x64' -ErrorAction Stop).InstallLocation
        if ($loc) { $paths += (Join-Path $loc 'dotnet.exe') }
    } catch { }
    $cmd = Get-Command dotnet -ErrorAction SilentlyContinue
    if ($cmd) { $paths += $cmd.Source }

    $best = $null
    foreach ($p in ($paths | Select-Object -Unique)) {
        if (-not (Test-Path $p)) { continue }
        $lines = & $p --list-sdks 2>$null
        foreach ($l in $lines) {
            $m = [regex]::Match([string]$l, '^(\d+)\.\d+\.\d+\s')
            if ($m.Success) {
                $major = [int]$m.Groups[1].Value
                if ($major -ge 8 -and ((-not $best) -or $major -gt $best.Major)) {
                    $best = [pscustomobject]@{ Path = $p; Major = $major }
                }
            }
        }
    }
    return $best
}

$failed = $false
$script:clock = [Diagnostics.Stopwatch]::StartNew()
$script:timing = New-Object System.Collections.Generic.List[string]
$form.Show()
[System.Windows.Forms.Application]::DoEvents()

try {
    Set-Progress 3 'Sistemde .NET denetleniyor...'
    $info = Get-DotnetInfo
    if ($info) {
        Set-Progress 40 ('.NET ' + $info.Major + ' sistemde zaten kurulu, indirme atlandı.')
        Pump-Wait 800
    } else {
        Set-Progress 8 '.NET 8 bileşeni indiriliyor ve kuruluyor (yalnızca bir kez)...'
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if (-not $winget) { throw 'winget bulunamadı. .NET 8 SDK kurup tekrar deneyin: dotnet.microsoft.com/download/dotnet/8.0' }
        $wp = Start-Process -FilePath $winget.Source -ArgumentList 'install --id Microsoft.DotNet.SDK.8 -e --silent --accept-source-agreements --accept-package-agreements' -WindowStyle Hidden -PassThru
        Wait-Proc $wp 8 40 40
        $info = Get-DotnetInfo
        if (-not $info) { throw '.NET 8 SDK kurulamadı (internet bağlantısını kontrol edin).' }
    }
    $dotnet = $info.Path
    Set-Progress 40 'Dosyalar hazırlanıyor...'

    if (Test-Path $work) { Remove-Item $work -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $work | Out-Null
    $bom = New-Object System.Text.UTF8Encoding($true)
    $csprojText = $csproj -replace 'net8\.0-windows', ('net' + $info.Major + '.0-windows')
    [IO.File]::WriteAllText((Join-Path $work 'ResimGosterici.csproj'), $csprojText, $bom)
    [IO.File]::WriteAllText((Join-Path $work 'App.xaml'), $appXaml, $bom)
    [IO.File]::WriteAllText((Join-Path $work 'App.xaml.cs'), $appCs, $bom)
    [IO.File]::WriteAllText((Join-Path $work 'MainWindow.xaml'), $mainXaml, $bom)
    [IO.File]::WriteAllText((Join-Path $work 'MainWindow.xaml.cs'), $mainCs, $bom)
    [IO.File]::WriteAllText((Join-Path $work 'MainWindow.Annot.cs'), $annotCs, $bom)
    [IO.File]::WriteAllText((Join-Path $work 'MainWindow.Ocr.cs'), $ocrCs, $bom)
    [IO.File]::WriteAllText((Join-Path $work 'MainWindow.Shot.cs'), $shotCs, $bom)
    [IO.File]::WriteAllText((Join-Path $work 'MainWindow.Translate.cs'), $translateCs, $bom)
    [IO.File]::WriteAllBytes((Join-Path $work 'TranslateIcon.png'), [Convert]::FromBase64String($transB64))
    [IO.File]::WriteAllBytes((Join-Path $work 'OcrIcon.png'), [Convert]::FromBase64String($ocrB64))
    [IO.File]::WriteAllBytes((Join-Path $work 'ShotIcon.png'), [Convert]::FromBase64String($shotB64))
    [IO.File]::WriteAllBytes((Join-Path $work 'ResimGosterici.ico'), [Convert]::FromBase64String($iconB64))
    Set-Progress 45 'Program derleniyor...'

    $env:DOTNET_CLI_TELEMETRY_OPTOUT = '1'
    $env:DOTNET_NOLOGO = '1'
    $proj = Join-Path $work 'ResimGosterici.csproj'
    $out = Join-Path $work 'out'
    $argList = 'publish "' + $proj + '" -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true -o "' + $out + '"'
    $bp = Start-Process -FilePath $dotnet -ArgumentList $argList -WindowStyle Hidden -PassThru -RedirectStandardOutput $buildOut -RedirectStandardError $buildErr
    Wait-Proc $bp 45 85 60
    if ($bp.ExitCode -ne 0) { throw 'Derleme başarısız oldu (hata ayrıntısı aşağıda).' }

    try { New-Item -ItemType Directory -Force -Path $target | Out-Null }
    catch { throw 'Program Files klasörüne yazılamıyor (güvenlik yazılımı engelliyor olabilir). Eski sürüme dokunulmadı.' }

    Set-Progress 86 'Eski sürümler kaldırılıyor...' 
    $running = @(Get-Process ResimGosterici -ErrorAction SilentlyContinue)
    foreach ($rp in $running) {
        try { $rp.Kill(); $null = $rp.WaitForExit(5000) } catch { }
    }
    # Önceki sürümlerin (V14-V25) küçük resim/kayıt değişikliklerini geri al
    foreach ($od in @(Get-ChildItem -LiteralPath $env:ProgramFiles -Directory -Filter 'ResimGosterici*' -ErrorAction SilentlyContinue)) {
        $ku = Join-Path $od.FullName 'Kaldir.ps1'
        if (Test-Path -LiteralPath $ku) {
            try { Start-Process -FilePath 'powershell.exe' -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $ku + '"') -WindowStyle Hidden -Wait } catch { }
        }
    }
    Remove-OldInstalls
    # Eski klasorler silinebildigi kadar silinir; kilitli kalan yeni kurulumu etkilemez
    Get-ChildItem -LiteralPath $env:ProgramFiles -Directory -Filter 'ResimGosterici*' -ErrorAction SilentlyContinue | Where-Object { $_.FullName -ne $target } | ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }

    Set-Progress 88 'Program Files klasörüne kopyalanıyor...'
    New-Item -ItemType Directory -Force -Path $target | Out-Null
    for ($try = 1; ; $try++) {
        try { Copy-Item (Join-Path $out 'ResimGosterici.exe') $exe -Force; break }
        catch {
            if ($try -ge 10) { throw ('Program dosyası yazılamadı (antivirüs engelliyor olabilir): ' + $_.Exception.Message) }
            Pump-Wait 500
        }
    }
    [IO.File]::WriteAllText((Join-Path $target 'Kaldir.ps1'), $uninstallPs, (New-Object System.Text.UTF8Encoding($true)))
    [IO.File]::WriteAllText((Join-Path $target 'Kaldir.bat'), $uninstall, (New-Object System.Text.UTF8Encoding($false)))

    Set-Progress 90 'Kısayollar oluşturuluyor...'
    $icoFile = Join-Path $target 'ResimGosterici.ico'
    $iconLoc = $exe + ',0'

    $shell = New-Object -ComObject WScript.Shell
    $links = @(
        (Join-Path $env:ProgramData ('Microsoft\Windows\Start Menu\Programs\' + $appName + '.lnk'))
    )
    Remove-Item (Join-Path $env:PUBLIC ('Desktop\' + $appName + '.lnk')) -Force -ErrorAction SilentlyContinue
    foreach ($lnk in $links) {
        $s = $shell.CreateShortcut($lnk)
        $s.TargetPath = $exe
        $s.WorkingDirectory = $target
        $s.IconLocation = $iconLoc
        $s.Save()
    }

    Set-Progress 94 'Varsayılan program olarak kaydediliyor...'
    $exts = '.jpg','.jpeg','.jpe','.jfif','.png','.bmp','.dib','.gif','.tif','.tiff','.ico','.jxr','.wdp'
    $progId = 'ResimGosterici.Image'
    $cmdValue = ('"{0}" "%1"' -f $exe)

    $app = 'HKLM:\SOFTWARE\Classes\Applications\ResimGosterici.exe'
    New-Key "$app\shell\open\command"
    New-Key "$app\SupportedTypes"
    Set-ItemProperty -Path $app -Name 'FriendlyAppName' -Value $appName
    Set-ItemProperty -Path "$app\shell\open\command" -Name '(default)' -Value $cmdValue

    Register-ImageProgId $progId

    $cap = 'HKLM:\SOFTWARE\ResimGosterici\Capabilities'
    New-Key "$cap\FileAssociations"
    Set-ItemProperty -Path $cap -Name 'ApplicationName' -Value $appName
    Set-ItemProperty -Path $cap -Name 'ApplicationDescription' -Value 'Hizli ve sade resim goruntuleyici'
    foreach ($e in $exts) {
        New-ItemProperty -Path "$cap\FileAssociations" -Name $e -Value $progId -PropertyType String -Force | Out-Null
        New-ItemProperty -Path "$app\SupportedTypes" -Name $e -Value '' -PropertyType String -Force | Out-Null
        $owp = "HKLM:\SOFTWARE\Classes\$e\OpenWithProgids"
        New-Key $owp
        New-ItemProperty -Path $owp -Name $progId -Value '' -PropertyType String -Force | Out-Null
    }
    New-Key 'HKLM:\SOFTWARE\RegisteredApplications'
    New-ItemProperty -Path 'HKLM:\SOFTWARE\RegisteredApplications' -Name $appName -Value 'SOFTWARE\ResimGosterici\Capabilities' -PropertyType String -Force | Out-Null

    Set-Progress 96 'Kayıt işlemleri tamamlanıyor...'
    $un = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\ResimGosterici'
    New-Key $un
    Set-ItemProperty -Path $un -Name 'DisplayName' -Value $appName
    Set-ItemProperty -Path $un -Name 'DisplayVersion' -Value 'V30'
    Set-ItemProperty -Path $un -Name 'DisplayIcon' -Value $iconLoc
    Set-ItemProperty -Path $un -Name 'Publisher' -Value 'Kisisel'
    Set-ItemProperty -Path $un -Name 'InstallLocation' -Value $target
    Set-ItemProperty -Path $un -Name 'UninstallString' -Value ('"{0}"' -f (Join-Path $target 'Kaldir.bat'))
    New-ItemProperty -Path $un -Name 'NoModify' -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path $un -Name 'NoRepair' -Value 1 -PropertyType DWord -Force | Out-Null

    try {
        Add-Type -Namespace Win32 -Name Shell -MemberDefinition '[System.Runtime.InteropServices.DllImport("shell32.dll")] public static extern void SHChangeNotify(int e, int f, System.IntPtr a, System.IntPtr b);'
        [Win32.Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)
    } catch { }

    try {
        $ie4 = Join-Path $env:SystemRoot 'System32\ie4uinit.exe'
        if (Test-Path $ie4) { Start-Process -FilePath $ie4 -ArgumentList '-show' -WindowStyle Hidden }
    } catch { }

    # Önbellek dosyalarına ve Dosya Gezgini'ne dokunulmaz; yalnızca simge yenileme bildirimi gönderilir
    try { [Win32.Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero) } catch { }

    Set-Progress 98 'Son işlemler...'
    $trOcr = $false
    try {
        $null = [Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime]
        $trOcr = @([Windows.Media.Ocr.OcrEngine]::AvailableRecognizerLanguages | Where-Object { $_.LanguageTag -like 'tr*' }).Count -gt 0
    } catch { }
    $after = Join-Path $target 'SonIslemler.ps1'
    [IO.File]::WriteAllText($after, $afterPs, (New-Object System.Text.UTF8Encoding($true)))
    $afterArgs = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $after + '"'
    if (-not $trOcr) { $afterArgs += ' -InstallOcr' }
    try { Start-Process -FilePath 'powershell.exe' -ArgumentList $afterArgs -WindowStyle Hidden } catch { }

    Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue
    Set-Progress 100 'Bitti'
    try { [IO.File]::AppendAllText((Join-Path $env:TEMP 'ResimGosterici-simge-tanilama.txt'), ("`r`nAdim sureleri:`r`n" + ($script:timing -join "`r`n") + "`r`n")) } catch { }
    $status.ForeColor = [System.Drawing.Color]::Red
    $status.Font = New-Object System.Drawing.Font('Segoe UI', 13, [System.Drawing.FontStyle]::Bold)
    $status.Text = 'Kurulum Tamamlandı'
    Pump-Wait 2000
}
catch {
    $failed = $true
    $status.ForeColor = [System.Drawing.Color]::Red
    $status.Font = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
    $status.Size = New-Object System.Drawing.Size(412, 38)
    $msg = $_.Exception.Message
    $status.Text = 'Kurulum başarısız: ' + $msg
    $closeBtn.Visible = $true
    $details = @()
    if ($msg -like 'Derleme*') { $details = @(Get-BuildErrors) }
    if ($details.Count -gt 0) {
        $bar.Visible = $false
        $pct.Visible = $false
        $box = New-Object System.Windows.Forms.TextBox
        $box.Multiline = $true
        $box.ReadOnly = $true
        $box.WordWrap = $true
        $box.ScrollBars = 'Vertical'
        $box.Font = New-Object System.Drawing.Font('Consolas', 9)
        $box.Location = New-Object System.Drawing.Point(24, 104)
        $box.Size = New-Object System.Drawing.Size(412, 175)
        $box.Text = ($details -join "`r`n")
        $panel.Controls.Add($box)
        $form.ClientSize = New-Object System.Drawing.Size(460, 340)
        $closeBtn.Location = New-Object System.Drawing.Point(350, 296)
    }
    [System.Windows.Forms.Application]::DoEvents()
    while ($form.Visible) {
        [System.Windows.Forms.Application]::DoEvents()
        Start-Sleep -Milliseconds 50
    }
}

$form.Close()
$form.Dispose()

