[CmdletBinding()]
param([switch]$VerifyOffscreen)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
if ($VerifyOffscreen) { [Windows.Media.RenderOptions]::ProcessRenderMode = 'SoftwareOnly' }
$root = Split-Path -Parent $PSScriptRoot
$version = (Get-Content (Join-Path $root 'VERSION.txt') -Raw).Trim()
$yellow = '#FFE000'
$labels = [ordered]@{ system='System information'; npu='NPU discovery (no benchmark)'; preflight='Preflight CPU load'; cpu='CPU performance'; memory='RAM memory'; storage='Storage (SSD / HDD)'; report='Finalize and report' }
$script:state = @{ process=$null; eventPath=$null; lines=0; active=$null; started=$null; stageStarted=$null; done=$false; report=$null; captured=$false; fatal=$false }
[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Title="AI PC Bench" Width="1420" Height="980" MinWidth="820" MinHeight="600" Background="#020403" Foreground="#C7C9CC" WindowStartupLocation="CenterScreen">
 <Window.Resources>
  <Style TargetType="TextBlock"><Setter Property="FontFamily" Value="Consolas"/><Setter Property="FontSize" Value="19"/></Style>
  <Style TargetType="Button"><Setter Property="FontFamily" Value="Consolas"/><Setter Property="FontSize" Value="17"/><Setter Property="Padding" Value="20,10"/><Setter Property="Margin" Value="10,0,0,0"/><Setter Property="Background" Value="#121613"/><Setter Property="Foreground" Value="#FFE000"/><Setter Property="BorderBrush" Value="#77755A"/><Setter Property="BorderThickness" Value="1"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="Frame" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" Padding="{TemplateBinding Padding}" CornerRadius="3"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border><ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Frame" Property="Background" Value="#34351A"/></Trigger><Trigger Property="IsPressed" Value="True"><Setter TargetName="Frame" Property="Background" Value="#535019"/></Trigger><Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Frame" Property="BorderBrush" Value="#FFE000"/></Trigger><Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
  </Style>
 </Window.Resources>
 <Viewbox Stretch="Uniform" Margin="30,18,30,22">
 <Grid x:Name="Surface" Width="1460" Height="940">
  <Grid.RowDefinitions><RowDefinition Height="150"/><RowDefinition Height="140"/><RowDefinition Height="140"/><RowDefinition Height="*"/><RowDefinition Height="58"/></Grid.RowDefinitions>
  <Grid>
   <Grid.ColumnDefinitions><ColumnDefinition Width="145"/><ColumnDefinition Width="*"/><ColumnDefinition Width="190"/><ColumnDefinition Width="145"/></Grid.ColumnDefinitions>
   <Image x:Name="Chip" Width="130" Height="135" HorizontalAlignment="Left" VerticalAlignment="Top"/>
   <StackPanel Grid.Column="1" Margin="10,2,0,0">
    <TextBlock FontFamily="Segoe UI" FontSize="68" FontWeight="Bold" Foreground="#F5F5F5"><Run Text="AI PC "/><Run Text="Bench" Foreground="#FFE000"/></TextBlock>
    <TextBlock Text="COMPREHENSIVE SYSTEM BENCHMARK" FontSize="23" Foreground="#A8ABAD"/>
    <TextBlock Text="KNOW YOUR PC. UNLOCK ITS POTENTIAL." Foreground="#DFCB42" Margin="0,4,0,0"/>
   </StackPanel>
   <StackPanel Grid.Column="2" Margin="0,18,0,0"><TextBlock Text="MEASURE"/><TextBlock Text="ANALYZE"/><TextBlock Text="OPTIMIZE"/><TextBlock Text="YOUR AI PC" Foreground="#FFE000"/></StackPanel>
   <Border Grid.Column="3" BorderBrush="#777777" BorderThickness="1,0,0,0" Margin="0,8,0,20"><StackPanel VerticalAlignment="Center" HorizontalAlignment="Center"><TextBlock Text="EXPC" FontWeight="Bold" Foreground="White" HorizontalAlignment="Center"/><TextBlock x:Name="Version" HorizontalAlignment="Center" Margin="0,6,0,14"/><Border Width="42" Height="3" Background="#FFE000"/></StackPanel></Border>
  </Grid>
  <Border Grid.Row="1" BorderBrush="#777B78" BorderThickness="1" CornerRadius="3" Padding="22,10">
   <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="90"/><ColumnDefinition Width="*"/><ColumnDefinition Width="370"/></Grid.ColumnDefinitions>
    <TextBlock Text="▣" FontSize="62" VerticalAlignment="Center" Foreground="#A9ADB5"/>
    <StackPanel Grid.Column="1" VerticalAlignment="Center"><TextBlock x:Name="System" Text="System:   Collecting..." TextTrimming="CharacterEllipsis"/><TextBlock x:Name="Cpu" Text="CPU:      —" TextTrimming="CharacterEllipsis"/><TextBlock x:Name="Gpu" Text="GPU:      —" TextTrimming="CharacterEllipsis"/><TextBlock x:Name="Ram" Text="RAM:      —"/><TextBlock x:Name="Os" Text="Windows:  —" TextTrimming="CharacterEllipsis"/></StackPanel>
    <StackPanel Grid.Column="2" VerticalAlignment="Center"><TextBlock Text="✓  Portable edition" Foreground="#FFE000"/><TextBlock Text="✓  Local results / reports"/><TextBlock Text="CPU · RAM · Storage" Margin="0,8,0,0"/><TextBlock Text="GPU / AI benchmark: not run" Foreground="#919794" FontSize="16"/></StackPanel>
   </Grid>
  </Border>
  <Grid Grid.Row="2" Margin="0,14,0,8"><Grid.RowDefinitions><RowDefinition Height="42"/><RowDefinition Height="46"/><RowDefinition Height="*"/></Grid.RowDefinitions>
   <TextBlock x:Name="Status" Text="Ready to benchmark" Foreground="#FFE000" FontSize="31" FontWeight="Bold"/>
   <Grid Grid.Row="1"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="130"/></Grid.ColumnDefinitions>
    <Border BorderBrush="#FFE000" BorderThickness="2" CornerRadius="3" Padding="3"><UniformGrid x:Name="Segments" Rows="1"/></Border>
    <TextBlock x:Name="Percent" Grid.Column="1" Text="—" FontSize="47" Foreground="#FFE000" FontWeight="Bold" HorizontalAlignment="Right" VerticalAlignment="Center"/>
   </Grid>
   <Grid Grid.Row="2" Margin="0,7,0,0"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="460"/></Grid.ColumnDefinitions><TextBlock x:Name="Operation" Text="Press Start to run the existing benchmark engine." Foreground="#E7D96D" TextTrimming="CharacterEllipsis"/><TextBlock x:Name="Elapsed" Grid.Column="1" Text="Elapsed: 00:00:00   Remaining: —" HorizontalAlignment="Right"/></Grid>
  </Grid>
  <Grid Grid.Row="3"><Grid.ColumnDefinitions><ColumnDefinition Width="910"/><ColumnDefinition Width="24"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
   <Grid><Grid.RowDefinitions><RowDefinition Height="310"/><RowDefinition Height="*"/></Grid.RowDefinitions>
    <Border BorderBrush="#565C58" BorderThickness="0,1,1,1" Padding="0,12,18,12"><StackPanel x:Name="StageRows"/></Border>
    <TextBox x:Name="Log" Grid.Row="1" Margin="0,14,0,0" Background="Transparent" Foreground="#C1C5C8" BorderThickness="0" IsReadOnly="True" FontFamily="Consolas" FontSize="17" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled"/>
   </Grid>
   <Grid Grid.Column="2" ClipToBounds="True"><Image x:Name="Tower" Stretch="UniformToFill"/><Border VerticalAlignment="Top" Height="1" Background="#626663"/></Grid>
  </Grid>
  <Grid Grid.Row="4" Margin="0,12,0,0"><TextBlock Text="Local engine · JSON / CSV / HTML" FontSize="16" Foreground="#8E9691" VerticalAlignment="Center"/><StackPanel Orientation="Horizontal" HorizontalAlignment="Right"><Button x:Name="Start" Content="START BENCHMARK"/><Button x:Name="Report" Content="OPEN REPORT" IsEnabled="False"/><Button x:Name="Results" Content="RESULTS FOLDER"/></StackPanel></Grid>
 </Grid>
 </Viewbox>
</Window>
'@
$window = [Windows.Markup.XamlReader]::Load([Xml.XmlNodeReader]::new($xaml))
$ui = @{}
foreach ($name in @('Surface','Chip','Tower','Version','System','Cpu','Gpu','Ram','Os','Status','Percent','Segments','Operation','Elapsed','StageRows','Log','Start','Report','Results')) { $ui[$name]=$window.FindName($name) }
$ui.Version.Text = "v$version"
$ui.Chip.Source = [Windows.Media.Imaging.BitmapImage]::new([uri](Join-Path $root 'assets\gui\processor.png'))
$ui.Tower.Source = [Windows.Media.Imaging.BitmapImage]::new([uri](Join-Path $root 'assets\gui\tower.png'))
$window.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([uri](Join-Path $root 'assets\icon.ico'))
$window.Width = [Math]::Min(1420,[Windows.SystemParameters]::WorkArea.Width * 0.94)
$window.Height = [Math]::Min(980,[Windows.SystemParameters]::WorkArea.Height * 0.94)
$segments = @()
1..32 | ForEach-Object { $b=[Windows.Controls.Border]::new(); $b.Background='#191C15'; $b.CornerRadius=[Windows.CornerRadius]::new(4); $b.Margin=[Windows.Thickness]::new(2,0,2,0); [void]$ui.Segments.Children.Add($b); $segments += $b }
$rows = @{}; $index=0
foreach ($key in $labels.Keys) {
    $index++
    $grid=[Windows.Controls.Grid]::new(); $grid.Height=40
    foreach ($width in @(405,250,92,115)) { $col=[Windows.Controls.ColumnDefinition]::new(); $col.Width=[Windows.GridLength]::new($width); [void]$grid.ColumnDefinitions.Add($col) }
    $label=[Windows.Controls.TextBlock]::new(); $label.Text="[$index/$($labels.Count)]  $($labels[$key])"; $label.FontSize=18; $label.VerticalAlignment='Center'
    $bar=[Windows.Controls.ProgressBar]::new(); $bar.Height=19; $bar.Foreground=$yellow; $bar.Background='#101511'; $bar.BorderBrush='#808782'; $bar.Maximum=100
    $value=[Windows.Controls.TextBlock]::new(); $value.Text='—'; $value.HorizontalAlignment='Center'; $value.VerticalAlignment='Center'; $value.FontSize=17
    $time=[Windows.Controls.TextBlock]::new(); $time.Text='—'; $time.HorizontalAlignment='Right'; $time.VerticalAlignment='Center'; $time.FontSize=17
    [Windows.Controls.Grid]::SetColumn($bar,1); [Windows.Controls.Grid]::SetColumn($value,2); [Windows.Controls.Grid]::SetColumn($time,3)
    foreach ($control in @($label,$bar,$value,$time)) { [void]$grid.Children.Add($control) }
    [void]$ui.StageRows.Children.Add($grid)
    $rows[$key]=@{ label=$label; bar=$bar; value=$value; time=$time }
}
function Get-DisplayValue($Value) { if ([string]::IsNullOrWhiteSpace([string]$Value)) { return '—' }; return [string]$Value }
function Set-Passport($result) {
    $ui.System.Text='System:   '+(Get-DisplayValue ($result.computer.manufacturer+' '+$result.computer.model))
    $ui.Cpu.Text='CPU:      '+(Get-DisplayValue $result.cpu.name)
    $ui.Gpu.Text='GPU:      '+(Get-DisplayValue ((@($result.gpus | ForEach-Object { $_.name })) -join '; '))
    $ui.Ram.Text='RAM:      '+(Get-DisplayValue $result.memory.total_gb)+' GB'
    $ui.Os.Text='Windows:  '+(Get-DisplayValue $result.operating_system.caption)+' / '+(Get-DisplayValue $result.operating_system.build_number)
}
function Add-GuiLog([string]$Message) { $ui.Log.AppendText(('['+(Get-Date -Format 'HH:mm:ss')+']  '+$Message+"`r`n")); $ui.Log.ScrollToEnd() }
function Open-GuiReport {
    try { if ($script:state.report -and (Test-Path -LiteralPath $script:state.report)) { Start-Process -FilePath $script:state.report -ErrorAction Stop } }
    catch { Add-GuiLog ('Could not open report: '+$_.Exception.Message) }
}
function Save-GuiRender([string]$Name) {
    $dir=Join-Path $root 'temp\gui-qa'; [void][IO.Directory]::CreateDirectory($dir)
    $surface=$ui.Surface; $surface.UpdateLayout()
    foreach ($scale in @(1.0,1.25,1.5)) {
        $bitmap=[Windows.Media.Imaging.RenderTargetBitmap]::new([int]($surface.ActualWidth*$scale),[int]($surface.ActualHeight*$scale),96*$scale,96*$scale,[Windows.Media.PixelFormats]::Pbgra32)
        $bitmap.Render($surface)
        $encoder=[Windows.Media.Imaging.PngBitmapEncoder]::new(); $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
        $stream=[IO.File]::Create((Join-Path $dir ("$Name-"+[int]($scale*100)+'.png')))
        try { $encoder.Save($stream) } finally { $stream.Dispose() }
    }
}
function Start-GuiBenchmark {
    if ($script:state.process -and -not $script:state.process.HasExited) { return }
    $dir=Join-Path $root 'temp'; [void][IO.Directory]::CreateDirectory($dir)
    $script:state.eventPath=Join-Path $dir ('gui-events-'+[guid]::NewGuid().ToString('N')+'.jsonl')
    [IO.File]::WriteAllText($script:state.eventPath,'')
    $script:state.lines=0; $script:state.done=$false; $script:state.fatal=$false; $script:state.captured=$false; $script:state.active=$null; $script:state.report=$null
    $script:state.started=[Diagnostics.Stopwatch]::StartNew()
    $ui.Start.IsEnabled=$false; $ui.Report.IsEnabled=$false; $ui.Status.Text='Running Benchmark...'; $ui.Percent.Text='—'; $ui.Log.Clear()
    foreach ($r in $rows.Values) { $r.bar.IsIndeterminate=$false; $r.bar.Value=0; $r.value.Text='—'; $r.time.Text='—'; $r.label.Foreground='#C7C9CC' }
    $info=[Diagnostics.ProcessStartInfo]::new(); $info.FileName=Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $runner=Join-Path $PSScriptRoot 'Start-Benchmark.ps1'
    $info.Arguments='-NoLogo -NoProfile -ExecutionPolicy Bypass -File "'+$runner+'" -GuiEventPath "'+$script:state.eventPath+'" -SuppressReportOpen'
    $info.UseShellExecute=$false; $info.CreateNoWindow=$true
    $script:state.process=[Diagnostics.Process]::Start($info)
    Add-GuiLog "Starting AI PC Bench v$version. Percent / ETA unavailable from engine."
}
function Receive-GuiEvent($event) {
    $key=[string]$event.stage
    switch ($event.type) {
        'start' {
            $script:state.active=$key; $script:state.stageStarted=[Diagnostics.Stopwatch]::StartNew()
            $rows[$key].bar.IsIndeterminate=$true; $rows[$key].value.Text='—'; $rows[$key].label.Foreground=$yellow
            $ui.Operation.Text=$labels[$key]+'...'; Add-GuiLog $ui.Operation.Text
        }
        'finish' {
            $r=$rows[$key]; $r.bar.IsIndeterminate=$false
            $r.time.Text=[TimeSpan]::FromSeconds($event.data.seconds).ToString('hh\:mm\:ss')
            $result=$event.data.result; $flag='done'
            if ($key -eq 'npu') { $flag='info' }
            if ($null -ne $result.PSObject.Properties['completed'] -and -not $result.completed) { $flag='partial' }
            $r.value.Text=$flag; $r.bar.Value=if ($flag -eq 'done') { 100 } else { 0 }; $r.label.Foreground=if ($flag -eq 'partial') { '#E5B867' } else { '#C7C9CC' }
            Add-GuiLog ($labels[$key]+': '+$flag+' ('+$r.time.Text+')')
            if ($key -eq 'system') {
                Set-Passport $result
            }
            if ($key -eq 'cpu') { Add-GuiLog ('CPU score: '+$result.score) }
            $script:state.active=$null
        }
        'done' {
            $script:state.done=$true; $script:state.active=$null; $script:state.report=$event.data.html
            $ui.Status.Text='Benchmark finished: '+$event.data.status
            $ui.Operation.Text='Warnings: '+$event.data.warnings+'  Errors: '+$event.data.errors+'  |  JSON / CSV / HTML saved'
            $ui.Percent.Text=if ($event.data.status -eq 'success') { '100%' } else { '—' }
            foreach ($s in $segments) { $s.Opacity=1; $s.Background=if ($event.data.status -eq 'success') { $yellow } else { '#655519' } }
            $ui.Report.IsEnabled=([bool]$script:state.report -and (Test-Path -LiteralPath $script:state.report))
            Add-GuiLog $ui.Operation.Text
            if ($VerifyOffscreen) { Save-GuiRender 'completed' }
            else {
                try { $config=Get-Content (Join-Path $root 'config\benchmark_config.json') -Raw | ConvertFrom-Json; if ($config.open_report_after_finish -and $ui.Report.IsEnabled) { Open-GuiReport } }
                catch { Add-GuiLog ('Report auto-open setting could not be read: '+$_.Exception.Message) }
            }
        }
        'fatal' {
            $script:state.fatal=$true; $script:state.active=$null
            $ui.Status.Text='Benchmark failed'; $ui.Operation.Text=[string]$event.data; Add-GuiLog ('ERROR: '+$event.data)
            if ($rows.ContainsKey($key)) { $rows[$key].bar.IsIndeterminate=$false; $rows[$key].value.Text='failed' }
        }
    }
}
$ui.Start.Add_Click({ try { Start-GuiBenchmark } catch { Add-GuiLog $_.Exception.Message; $ui.Start.IsEnabled=$true } })
$ui.Report.Add_Click({ Open-GuiReport })
$ui.Results.Add_Click({ $path=Join-Path $root 'reports'; [void][IO.Directory]::CreateDirectory($path); Start-Process explorer.exe -ArgumentList ('"'+$path+'"') })
$timer=[Windows.Threading.DispatcherTimer]::new(); $timer.Interval=[TimeSpan]::FromMilliseconds(150)
$script:passportJob=$null
$timer.Add_Tick({
    try {
        if ($script:passportJob -and $script:passportJob.State -in @('Completed','Failed')) {
            $passport=@(Receive-Job $script:passportJob -ErrorAction SilentlyContinue) | Select-Object -Last 1
            if ($passport) { Set-Passport $passport }
            Remove-Job $script:passportJob; $script:passportJob=$null
        }
        $st=$script:state
        if (-not $st.process) { return }
        $lines=@(Get-Content -LiteralPath $st.eventPath -Encoding UTF8)
        while ($st.lines -lt $lines.Count) {
            try { $event=$lines[$st.lines] | ConvertFrom-Json } catch { break }
            Receive-GuiEvent $event; $st.lines++
        }
        if (-not $st.done -and -not $st.fatal) {
            $ui.Elapsed.Text='Elapsed: '+$st.started.Elapsed.ToString('hh\:mm\:ss')+'   Remaining: —'
            if ($st.active) {
                $rows[$st.active].time.Text=$st.stageStarted.Elapsed.ToString('hh\:mm\:ss')
                $phase=($st.started.Elapsed.TotalMilliseconds / 180) % $segments.Count
                for ($i=0;$i -lt $segments.Count;$i++) { $distance=[Math]::Abs($i-$phase); $distance=[Math]::Min($distance,32-$distance); $strength=[Math]::Exp(-$distance*$distance/2); $segments[$i].Background=[Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb([byte](25+230*$strength),[byte](28+196*$strength),[byte](21+45*$strength))) }
                if ($VerifyOffscreen -and $st.active -eq 'cpu' -and $st.stageStarted.Elapsed.TotalSeconds -gt 2 -and -not $st.captured) { Save-GuiRender 'running'; $st.captured=$true }
            }
        }
        if ($st.process.HasExited) {
            $ui.Start.IsEnabled=$true
            if (-not $st.done -and -not $st.fatal) { $st.fatal=$true; $ui.Status.Text='Engine exited without a final result'; Add-GuiLog ('Engine exit code: '+$st.process.ExitCode) }
            if ($VerifyOffscreen) { $timer.Stop(); $window.Close() }
        }
        if ($VerifyOffscreen -and $st.started.Elapsed.TotalMinutes -gt 5) { $st.process.Kill(); throw 'Offscreen verification timed out.' }
    } catch { Add-GuiLog ('GUI ERROR: '+$_.Exception.Message); if ($VerifyOffscreen) { $timer.Stop(); $window.Close() } }
})
$window.Add_Closing({ param($sender,$e) if ($script:state.process -and -not $script:state.process.HasExited) { $e.Cancel=$true; Add-GuiLog 'Benchmark is running. Wait for completion before closing.' } })
$window.Add_Closed({ $timer.Stop(); if ($script:state.process) { $script:state.process.Dispose() }; if ($script:passportJob) { Stop-Job $script:passportJob; Remove-Job $script:passportJob } })
$window.Add_ContentRendered({
    $timer.Start()
    if ($VerifyOffscreen) { Start-GuiBenchmark }
    else { $script:passportJob=Start-Job -ArgumentList $PSScriptRoot,$version -ScriptBlock { param($scripts,$v) & (Join-Path $scripts 'Collect-SystemInfo.ps1') -RunId 'passport' -BenchmarkVersion $v } }
})
if ($VerifyOffscreen) { $window.ShowActivated=$false; $window.ShowInTaskbar=$false; $window.WindowStartupLocation='Manual'; $window.Left=-30000; $window.Top=-30000 }
Add-GuiLog 'Ready. CPU, RAM and Storage are measured; GPU / AI benchmarks are not implemented.'
[void]$window.ShowDialog()
if ($VerifyOffscreen -and (-not $script:state.done -or $script:state.fatal)) { exit 1 }
