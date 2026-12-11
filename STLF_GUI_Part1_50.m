function STLF_GUI_Part1_50
 
%% ----------------------------- THEME -----------------------------------
C.bg      = [0.957 0.965 0.984];
C.card    = [1 1 1];
C.text    = [0.12 0.16 0.24];
C.muted   = [0.45 0.50 0.58];
C.primary = [0.23 0.51 0.96];
C.primaryL= [0.91 0.94 1.00];
C.dt      = [0.96 0.52 0.16];
C.actual  = [0.20 0.22 0.28];
C.green   = [0.06 0.66 0.46];
C.greenL  = [0.86 0.97 0.92];
C.amberL  = [1.00 0.95 0.86];
C.purple  = [0.49 0.36 0.93];

S = struct('TT', [], 'file', '', 'res', []);

%% ----------------------------- FIGURE ----------------------------------
fig = uifigure('Name', 'Short-Term Load Forecasting  |  Phase 1 (50%) - Decision Tree', ...
               'Position', [40 40 1440 840], 'Color', C.bg);
root = uigridlayout(fig, [2 1], 'RowHeight', {72, '1x'}, ...
       'Padding', [0 0 0 0], 'RowSpacing', 0, 'BackgroundColor', C.bg);

%% ----------------------------- HEADER ----------------------------------
hdr = uigridlayout(root, [2 2], 'RowHeight', {'1x', '1x'}, ...
      'ColumnWidth', {'1x', 220}, 'Padding', [24 10 24 10], ...
      'RowSpacing', 0, 'BackgroundColor', C.card);
h1 = uilabel(hdr, 'Text', 'Short-Term Load Forecasting', ...
     'FontSize', 22, 'FontWeight', 'bold', 'FontColor', C.text);
h1.Layout.Row = 1; h1.Layout.Column = 1;
h2 = uilabel(hdr, 'Text', ['Phase 1 (50% implementation)  •  Decision Tree  •  ', ...
     'Elia Belgium grid load'], 'FontSize', 13, 'FontColor', C.muted);
h2.Layout.Row = 2; h2.Layout.Column = 1;
lblStatus = uilabel(hdr, 'Text', '●  Waiting for dataset', 'FontSize', 13, ...
     'FontWeight', 'bold', 'FontColor', [0.70 0.45 0.05], ...
     'BackgroundColor', C.amberL, 'HorizontalAlignment', 'center');
lblStatus.Layout.Row = [1 2]; lblStatus.Layout.Column = 2;

%% ----------------------------- BODY ------------------------------------
body = uigridlayout(root, [1 2], 'ColumnWidth', {300, '1x'}, ...
       'Padding', [16 16 16 16], 'ColumnSpacing', 16, 'BackgroundColor', C.bg);

% ============ SIDEBAR ============
side = uipanel(body, 'BackgroundColor', C.card, 'BorderType', 'none');
sg = uigridlayout(side, [13 2], 'ColumnWidth', {'1x', '1x'}, ...
     'RowHeight', {20, 38, 58, 20, 28, 28, 28, 20, 72, 44, 38, 20, '1x'}, ...
     'Padding', [18 18 18 18], 'RowSpacing', 10, 'BackgroundColor', C.card);

secLabel(sg, 'DATASET', 1);
btnLoad = uibutton(sg, 'Text', 'Load Dataset (.xlsx / .csv)', ...
          'FontSize', 13, 'FontWeight', 'bold', ...
          'BackgroundColor', C.primaryL, 'FontColor', C.primary, ...
          'ButtonPushedFcn', @(~,~) onLoad());
btnLoad.Layout.Row = 2; btnLoad.Layout.Column = [1 2];
lblFile = uilabel(sg, 'Text', 'No file loaded', 'FontColor', C.muted, ...
          'FontSize', 12, 'WordWrap', 'on', 'VerticalAlignment', 'top');
lblFile.Layout.Row = 3; lblFile.Layout.Column = [1 2];

secLabel(sg, 'MODEL SETTINGS  (DECISION TREE)', 4);
fieldLabel(sg, 'Resolution', 5);
ddRes = uidropdown(sg, 'Items', {'Hourly', '15-minute'}, 'Value', 'Hourly', 'FontSize', 12);
ddRes.Layout.Row = 5; ddRes.Layout.Column = 2;
fieldLabel(sg, 'Horizon', 6);
ddHor = uidropdown(sg, 'Items', {'Hour-ahead', 'Day-ahead'}, 'Value', 'Hour-ahead', 'FontSize', 12);
ddHor.Layout.Row = 6; ddHor.Layout.Column = 2;
fieldLabel(sg, 'Min leaf size', 7);
spLeaf = uispinner(sg, 'Limits', [1 100], 'Step', 1, 'Value', 5, ...
         'RoundFractionalValues', 'on', 'FontSize', 12);
spLeaf.Layout.Row = 7; spLeaf.Layout.Column = 2;

secLabel(sg, 'DATA SPLIT', 8);
lblSplit = uilabel(sg, 'Text', sprintf(['Training      Jan 2015 – Dec 2022\n', ...
           'Testing        Jan 2023 – Dec 2024\nPrediction   Jan 2025 – 2026']), ...
           'FontSize', 12, 'FontColor', C.text, 'BackgroundColor', [0.97 0.98 1], ...
           'WordWrap', 'on');
lblSplit.Layout.Row = 9; lblSplit.Layout.Column = [1 2];

btnRun = uibutton(sg, 'Text', 'Train Decision Tree & Forecast', 'FontSize', 14, ...
         'FontWeight', 'bold', 'BackgroundColor', C.primary, ...
         'FontColor', [1 1 1], 'Enable', 'off', ...
         'ButtonPushedFcn', @(~,~) onRun());
btnRun.Layout.Row = 10; btnRun.Layout.Column = [1 2];
btnExport = uibutton(sg, 'Text', 'Export Results to Excel', 'FontSize', 12, ...
         'FontWeight', 'bold', 'BackgroundColor', C.greenL, ...
         'FontColor', C.green, 'Enable', 'off', ...
         'ButtonPushedFcn', @(~,~) onExport());
btnExport.Layout.Row = 11; btnExport.Layout.Column = [1 2];

secLabel(sg, 'ACTIVITY LOG', 12);
txtLog = uitextarea(sg, 'Editable', 'off', 'FontSize', 11, ...
         'FontColor', C.muted, 'BackgroundColor', [0.98 0.985 0.995], ...
         'Value', {'Phase 1 (50%): Decision Tree forecasting.', ...
                   'Load the dataset to begin.'});
txtLog.Layout.Row = 13; txtLog.Layout.Column = [1 2];

% ============ TABS ============
tg = uitabgroup(body);
tabDash = uitab(tg, 'Title', '  Dashboard  ',            'BackgroundColor', C.bg);
tabTest = uitab(tg, 'Title', '  Test Results 2023-24  ', 'BackgroundColor', C.bg);
tabPred = uitab(tg, 'Title', '  Prediction 2025-26  ',   'BackgroundColor', C.bg);
tabAna  = uitab(tg, 'Title', '  Analysis  ',             'BackgroundColor', C.bg);
tabMet  = uitab(tg, 'Title', '  Metrics  ',              'BackgroundColor', C.bg);

% ---------- Dashboard ----------
dg = uigridlayout(tabDash, [3 1], 'RowHeight', {118, 40, '1x'}, ...
     'Padding', [14 14 14 14], 'RowSpacing', 12, 'BackgroundColor', C.bg);
cg = uigridlayout(dg, [1 4], 'ColumnSpacing', 12, 'Padding', [0 0 0 0], ...
     'BackgroundColor', C.bg);
K1 = makeCard(cg, 'DECISION TREE  •  TEST MAPE',       C.dt);
K2 = makeCard(cg, 'DECISION TREE  •  PREDICTION MAPE', C.dt);
K3 = makeCard(cg, 'ENGINEERED FEATURES',               C.purple);
K4 = makeCard(cg, 'SAMPLES  (TRAIN / TEST / PRED)',    C.green);

ctrl = uigridlayout(dg, [1 8], 'ColumnWidth', {50, 190, 50, 150, 50, 80, '1x', 160}, ...
       'Padding', [12 4 12 4], 'ColumnSpacing', 8, 'BackgroundColor', C.card);
uilabel(ctrl, 'Text', 'View', 'FontColor', C.muted, 'FontWeight', 'bold');
ddView = uidropdown(ctrl, 'Items', {'Prediction 2025-2026', 'Test 2023-2024'}, ...
         'Value', 'Prediction 2025-2026', 'ValueChangedFcn', @(~,~) onViewChange());
uilabel(ctrl, 'Text', 'Start', 'FontColor', C.muted, 'FontWeight', 'bold');
dpStart = uidatepicker(ctrl, 'DisplayFormat', 'dd-MMM-yyyy', ...
          'ValueChangedFcn', @(~,~) updateMainPlot());
uilabel(ctrl, 'Text', 'Days', 'FontColor', C.muted, 'FontWeight', 'bold');
spDays = uispinner(ctrl, 'Limits', [1 400], 'Value', 7, 'RoundFractionalValues', 'on', ...
         'ValueChangedFcn', @(~,~) updateMainPlot());
uilabel(ctrl, 'Text', '');
lblWin = uilabel(ctrl, 'Text', '', 'FontColor', C.muted, 'HorizontalAlignment', 'right');

axMain = uiaxes(dg);
styleAx(axMain, 'Load overview', 'Time', 'Load (MW)');

% ---------- Result tables ----------
[tblTest, lblTest] = makeTableTab(tabTest, ...
    'Testing set (Jan 2023 – Dec 2024): actual value, predicted value and error');
[tblPred, lblPred] = makeTableTab(tabPred, ...
    'Prediction set (Jan 2025 – 2026): actual value, predicted value and error');

% ---------- Analysis ----------
ag = uigridlayout(tabAna, [2 2], 'Padding', [14 14 14 14], ...
     'RowSpacing', 14, 'ColumnSpacing', 14, 'BackgroundColor', C.bg);
axSc    = uiaxes(ag); styleAx(axSc,    'Decision Tree: actual vs predicted', 'Actual (MW)', 'Predicted (MW)');
axDaily = uiaxes(ag); styleAx(axDaily, 'Prediction 2025-2026: daily average load', 'Date', 'Load (MW)');
axHist  = uiaxes(ag); styleAx(axHist,  'Error distribution (prediction set)', 'Error = Actual - Predicted (MW)', 'Count');
axImp   = uiaxes(ag); styleAx(axImp,   'Decision Tree predictor importance', 'Importance', '');

% ---------- Metrics ----------
mg = uigridlayout(tabMet, [3 2], 'RowHeight', {24, 110, '1x'}, ...
     'Padding', [14 14 14 14], 'RowSpacing', 10, 'ColumnSpacing', 14, ...
     'BackgroundColor', C.bg);
lm = uilabel(mg, 'Text', 'Decision Tree performance metrics', 'FontSize', 15, ...
     'FontWeight', 'bold', 'FontColor', C.text);
lm.Layout.Row = 1; lm.Layout.Column = [1 2];
tblMet = uitable(mg, 'FontSize', 12, 'RowName', {});
tblMet.Layout.Row = 2; tblMet.Layout.Column = [1 2];
axBar = uiaxes(mg); styleAx(axBar, 'Error: test vs prediction set', '', '%');
axBar.Layout.Row = 3; axBar.Layout.Column = 1;
tblMon = uitable(mg, 'FontSize', 12, 'RowName', {});
tblMon.Layout.Row = 3; tblMon.Layout.Column = 2;

% Auto-load the dataset if it sits next to the app
defFile = fullfile(pwd, 'Elia_Belgium_Load_Dataset.xlsx');
if isfile(defFile)
    drawnow;
    loadFile(defFile);
end

%% =======================================================================
%                          NESTED CALLBACKS
%% =======================================================================
    function onLoad()
        [f, p] = uigetfile({'*.xlsx;*.xls;*.csv', 'Load data (*.xlsx, *.xls, *.csv)'}, ...
                           'Select load dataset', 'Elia_Belgium_Load_Dataset.xlsx');
        figure(fig);
        if isequal(f, 0), return; end
        loadFile(fullfile(p, f));
    end

    function loadFile(fp)
        d = uiprogressdlg(fig, 'Title', 'Loading dataset', ...
            'Message', 'Reading file... (large Excel files take about a minute)', ...
            'Indeterminate', 'on');
        try
            S.TT   = readLoadData(fp);
            S.file = fp;
        catch ME
            close(d);
            uialert(fig, ME.message, 'Could not read file');
            return;
        end
        close(d);
        [~, nm, ex] = fileparts(fp);
        lblFile.Text = sprintf('%s%s\n%s records  •  %s → %s', nm, ex, ...
            addCommas(height(S.TT)), datestr(S.TT.Time(1), 'dd-mmm-yyyy'), ...
            datestr(S.TT.Time(end), 'dd-mmm-yyyy'));
        lblFile.FontColor = C.text;
        logMsg(sprintf('Loaded %s records (%d missing values).', ...
               addCommas(height(S.TT)), sum(isnan(S.TT.Load))));
        btnRun.Enable = 'on';
        setStatus('●  Dataset loaded', C.primary, C.primaryL);
        plotOverview();
    end

    function onRun()
        if isempty(S.TT), return; end
        btnRun.Enable = 'off'; btnLoad.Enable = 'off';
        setStatus('●  Training...', [0.70 0.45 0.05], C.amberL);
        d = uiprogressdlg(fig, 'Title', 'Decision Tree Forecast', 'Message', 'Starting...', 'Value', 0);
        o.resolution = ddRes.Value;
        o.horizon    = ddHor.Value;
        o.minLeaf    = spLeaf.Value;
        logMsg(sprintf('Run: %s, %s, min leaf %d.', o.resolution, o.horizon, o.minLeaf));
        try
            tic;
            S.res = runForecastDT(S.TT, o, @(v, msg) onProgress(d, v, msg));
            el = toc;
        catch ME
            close(d);
            btnRun.Enable = 'on'; btnLoad.Enable = 'on';
            setStatus('●  Error', [0.80 0.15 0.15], [1 0.92 0.92]);
            uialert(fig, ME.message, 'Forecasting failed');
            logMsg(['ERROR: ' ME.message]);
            return;
        end
        close(d);
        logMsg(sprintf('Finished in %.1f s. Train %s / Test %s / Prediction %s samples.', ...
               el, addCommas(S.res.nTrain), addCommas(S.res.nTest), addCommas(S.res.nPred)));
        showResults();
        btnRun.Enable = 'on'; btnLoad.Enable = 'on'; btnExport.Enable = 'on';
        setStatus('●  Forecast complete', C.green, C.greenL);
    end

    function onProgress(d, v, msg)
        d.Value = v; d.Message = msg;
        logMsg(msg); drawnow;
    end

    function onExport()
        if isempty(S.res), return; end
        [f, p] = uiputfile('*.xlsx', 'Save results', 'STLF_DT_Phase1_Results.xlsx');
        figure(fig);
        if isequal(f, 0), return; end
        fp = fullfile(p, f);
        d = uiprogressdlg(fig, 'Title', 'Exporting', 'Message', 'Writing Excel file...', ...
            'Indeterminate', 'on');
        try
            if isfile(fp), delete(fp); end
            writetable(S.res.Metrics,   fp, 'Sheet', 'Metrics');
            writetable(S.res.TestTable, fp, 'Sheet', 'Test_2023_2024');
            writetable(S.res.PredTable, fp, 'Sheet', 'Prediction_2025_2026');
            writetable(S.res.Monthly,   fp, 'Sheet', 'Monthly_2025_2026');
            close(d);
            logMsg(['Exported: ' fp]);
            uialert(fig, ['Results saved to ' fp], 'Export complete', 'Icon', 'success');
        catch ME
            close(d);
            uialert(fig, ME.message, 'Export failed');
        end
    end

    function onViewChange()
        if isempty(S.res), return; end
        T = currentViewTable();
        d0 = dateshift(T.Datetime(1), 'start', 'day');
        d1 = dateshift(T.Datetime(end), 'start', 'day');
        dpStart.Value  = NaT;
        dpStart.Limits = [d0 d1];
        dpStart.Value  = d0;
        updateMainPlot();
    end

%% =======================================================================
%                          NESTED DISPLAY HELPERS
%% =======================================================================
    function showResults()
        R = S.res;
        K1.val.Text = sprintf('%.2f %%', R.m.te.MAPE);
        K1.sub.Text = sprintf('MAE %.1f MW  •  RMSE %.1f  •  R² %.3f', R.m.te.MAE, R.m.te.RMSE, R.m.te.R2);
        K2.val.Text = sprintf('%.2f %%', R.m.pr.MAPE);
        K2.sub.Text = sprintf('MAE %.1f MW  •  RMSE %.1f  •  R² %.3f', R.m.pr.MAE, R.m.pr.RMSE, R.m.pr.R2);
        K3.val.Text = sprintf('%d', numel(R.featNames));
        K3.sub.Text = 'Calendar, holiday, lag & rolling';
        K4.val.Text = sprintf('%s', addCommas(R.nTrain));
        K4.val.FontSize = 24;
        K4.sub.Text = sprintf('Test %s  •  Pred %s', addCommas(R.nTest), addCommas(R.nPred));

        fillTable(tblTest, R.TestTable);
        fillTable(tblPred, R.PredTable);
        lblTest.Text = sprintf('Testing set (Jan 2023 – Dec 2024)  •  %s rows  •  DT MAE %.1f MW  •  MAPE %.2f %%', ...
            addCommas(height(R.TestTable)), R.m.te.MAE, R.m.te.MAPE);
        lblPred.Text = sprintf('Prediction set (Jan 2025 – 2026)  •  %s rows  •  DT MAE %.1f MW  •  MAPE %.2f %%', ...
            addCommas(height(R.PredTable)), R.m.pr.MAE, R.m.pr.MAPE);

        Mt = R.Metrics;
        Mt{:, 3:end} = round(Mt{:, 3:end}, 4);
        tblMet.Data = Mt;
        tblMet.ColumnName = {'Model', 'Data set', 'MAE (MW)', 'RMSE (MW)', ...
                             'MAPE (%)', 'WAPE (%)', 'R²'};
        Mo = R.Monthly;
        Mo.Month.Format = 'MMM-yyyy';
        Mo{:, 2:end} = round(Mo{:, 2:end}, 1);
        tblMon.Data = Mo;
        tblMon.ColumnName = {'Month', 'Actual (MW)', 'DT Predicted (MW)', 'DT MAE (MW)'};

        plotAnalysis();
        plotBars();
        onViewChange();
        tg.SelectedTab = tabDash;
    end

    function T = currentViewTable()
        if startsWith(ddView.Value, 'Test')
            T = S.res.TestTable;
        else
            T = S.res.PredTable;
        end
    end

    function updateMainPlot()
        if isempty(S.res) || isnat(dpStart.Value), return; end
        T  = currentViewTable();
        t0 = dpStart.Value;
        t1 = t0 + days(spDays.Value);
        k  = T.Datetime >= t0 & T.Datetime < t1;
        cla(axMain); hold(axMain, 'on');
        if any(k)
            plot(axMain, T.Datetime(k), T.Actual_MW(k), '-', 'Color', C.actual, 'LineWidth', 2);
            plot(axMain, T.Datetime(k), T.DT_Predicted_MW(k), '--', 'Color', C.dt, 'LineWidth', 1.6);
            legend(axMain, {'Actual', 'Decision Tree'}, ...
                   'Location', 'northeast', 'Box', 'off', 'TextColor', C.text);
            lblWin.Text = sprintf('Window MAE  %.1f MW', mean(abs(T.DT_Error_MW(k))));
        else
            lblWin.Text = 'No data in this window';
        end
        hold(axMain, 'off');
        axMain.Title.String = sprintf('%s  —  Actual vs Predicted Load (Decision Tree)', ddView.Value);
        axis(axMain, 'tight');
    end

    function plotOverview()
        DTT = retime(S.TT, 'daily', 'mean');
        y = year(DTT.Time);
        cla(axMain); hold(axMain, 'on');
        k1 = y <= 2022; k2 = y >= 2023 & y <= 2024; k3 = y >= 2025;
        plot(axMain, DTT.Time(k1), DTT.Load(k1), 'Color', C.primary, 'LineWidth', 1);
        plot(axMain, DTT.Time(k2), DTT.Load(k2), 'Color', C.green, 'LineWidth', 1);
        plot(axMain, DTT.Time(k3), DTT.Load(k3), 'Color', C.dt, 'LineWidth', 1);
        hold(axMain, 'off');
        legend(axMain, {'Training 2015-22', 'Testing 2023-24', 'Prediction 2025-26'}, ...
               'Location', 'northeast', 'Box', 'off', 'TextColor', C.text);
        axMain.Title.String = 'Daily average load — data split overview';
        axis(axMain, 'tight');
    end

    function plotAnalysis()
        R = S.res; P = R.PredTable;
        a = P.Actual_MW;
        idx = 1:numel(a);
        if numel(a) > 15000, idx = round(linspace(1, numel(a), 15000)); end
        lims = [min(a) max(a)];

        cla(axSc);
        scatter(axSc, a(idx), P.DT_Predicted_MW(idx), 6, C.dt, 'filled', 'MarkerFaceAlpha', 0.25);
        hold(axSc, 'on'); plot(axSc, lims, lims, '--', 'Color', C.actual, 'LineWidth', 1.2); hold(axSc, 'off');
        axSc.Title.String = sprintf('Decision Tree: actual vs predicted  (R² = %.4f)', R.m.pr.R2);
        axis(axSc, 'tight');

        cla(axDaily);
        Dd = retime(table2timetable(P(:, {'Datetime','Actual_MW','DT_Predicted_MW'})), 'daily', 'mean');
        plot(axDaily, Dd.Datetime, Dd.Actual_MW, '-', 'Color', C.actual, 'LineWidth', 1.3);
        hold(axDaily, 'on');
        plot(axDaily, Dd.Datetime, Dd.DT_Predicted_MW, '--', 'Color', C.dt, 'LineWidth', 1.1);
        hold(axDaily, 'off');
        legend(axDaily, {'Actual', 'Decision Tree'}, 'Box', 'off', 'TextColor', C.text);
        axis(axDaily, 'tight');

        cla(axHist);
        histogram(axHist, P.DT_Error_MW, 80, 'FaceColor', C.dt, 'FaceAlpha', 0.6, 'EdgeColor', 'none');

        cla(axImp);
        [v, o] = sort(R.imp, 'ascend');
        barh(axImp, v, 'FaceColor', C.dt, 'EdgeColor', 'none', 'BarWidth', 0.65);
        axImp.YTick = 1:numel(o);
        axImp.YTickLabel = R.featNames(o);
        axis(axImp, 'tight');
    end

    function plotBars()
        m = S.res.m;
        M = [m.te.MAPE m.pr.MAPE; m.te.WAPE m.pr.WAPE];
        cla(axBar);
        b = bar(axBar, M, 'EdgeColor', 'none', 'BarWidth', 0.7);
        b(1).FaceColor = C.dt; b(2).FaceColor = C.purple;
        axBar.XTick = 1:2;
        axBar.XTickLabel = {'MAPE', 'WAPE'};
        legend(axBar, {'Test 2023-24', 'Prediction 2025-26'}, 'Box', 'off', ...
               'Location', 'northwest', 'TextColor', C.text);
    end

    function fillTable(tbl, T)
        T.Datetime.Format = 'dd-MMM-yyyy HH:mm';
        T{:, 2:end} = round(T{:, 2:end}, 2);
        tbl.Data = T;
        tbl.ColumnName = {'Date-Time', 'Actual (MW)', 'DT Predicted (MW)', ...
                          'Error (MW)', '|Error| (MW)', 'APE (%)'};
        try
            removeStyle(tbl);
            addStyle(tbl, uistyle('BackgroundColor', [1.00 0.96 0.92]), 'column', 3:6);
            addStyle(tbl, uistyle('FontWeight', 'bold'), 'column', 2);
        catch
        end
    end

    function [tbl, lbl] = makeTableTab(tab, ttl)
        g = uigridlayout(tab, [2 1], 'RowHeight', {30, '1x'}, ...
            'Padding', [14 14 14 14], 'RowSpacing', 8, 'BackgroundColor', C.bg);
        lbl = uilabel(g, 'Text', ttl, 'FontSize', 14, 'FontWeight', 'bold', 'FontColor', C.text);
        tbl = uitable(g, 'FontSize', 12, 'RowName', 'numbered', 'ColumnSortable', true);
    end

    function K = makeCard(parent, ttl, clr)
        p = uipanel(parent, 'BackgroundColor', C.card, 'BorderType', 'none');
        g = uigridlayout(p, [4 1], 'RowHeight', {4, 18, '1x', 18}, ...
            'Padding', [16 10 16 10], 'RowSpacing', 4, 'BackgroundColor', C.card);
        uilabel(g, 'Text', '', 'BackgroundColor', clr);
        uilabel(g, 'Text', ttl, 'FontSize', 11, 'FontWeight', 'bold', 'FontColor', C.muted);
        K.val = uilabel(g, 'Text', '—', 'FontSize', 28, 'FontWeight', 'bold', 'FontColor', clr);
        K.sub = uilabel(g, 'Text', 'Run the forecast to see results', 'FontSize', 11, 'FontColor', C.muted);
    end

    function secLabel(g, txt, row)
        l = uilabel(g, 'Text', txt, 'FontSize', 11, 'FontWeight', 'bold', 'FontColor', C.primary);
        l.Layout.Row = row; l.Layout.Column = [1 2];
    end

    function fieldLabel(g, txt, row)
        l = uilabel(g, 'Text', txt, 'FontSize', 12, 'FontColor', C.text);
        l.Layout.Row = row; l.Layout.Column = 1;
    end

    function styleAx(ax, ttl, xl, yl)
        ax.Color = C.card;
        ax.BackgroundColor = C.card;
        ax.XColor = C.muted; ax.YColor = C.muted;
        ax.GridColor = [0.80 0.83 0.88]; ax.GridAlpha = 0.6;
        ax.XGrid = 'on'; ax.YGrid = 'on';
        ax.Box = 'off'; ax.FontSize = 11;
        title(ax, ttl, 'Color', C.text, 'FontWeight', 'bold', 'FontSize', 13);
        xlabel(ax, xl); ylabel(ax, yl);
    end

    function setStatus(txt, fc, bc)
        lblStatus.Text = txt; lblStatus.FontColor = fc; lblStatus.BackgroundColor = bc;
    end

    function logMsg(s)
        txtLog.Value = [txtLog.Value(:); {sprintf('[%s] %s', datestr(now, 'HH:MM:SS'), s)}];
        try, scroll(txtLog, 'bottom'); catch, end
        drawnow limitrate;
    end
end

%% =======================================================================
%                 FORECASTING ENGINE  (DECISION TREE)
%% =======================================================================
function TT = readLoadData(fp)
    opts = detectImportOptions(fp);
    opts = setvartype(opts, opts.VariableNames{1}, 'char');
    opts = setvartype(opts, opts.VariableNames{2}, 'double');
    raw  = readtable(fp, opts);
    ts = string(raw{:, 1});
    ts = regexprep(ts, '[+-]\d\d:\d\d$', '');   % strip UTC offset
    ts = strrep(ts, 'T', ' ');
    tm = datetime(ts, 'InputFormat', 'yyyy-MM-dd HH:mm:ss');
    v  = ~isnat(tm);
    if ~any(v)
        error('Could not parse the date column. Expected format: 2015-01-01T00:15:00+01:00');
    end
    TT = timetable(tm(v), raw{v, 2}, 'VariableNames', {'Load'});
    TT = sortrows(TT);
end

function R = runForecastDT(TT, o, pf)
    % ---- Pre-processing ----
    pf(0.05, 'Resampling time series...');
    if strcmpi(o.resolution, 'Hourly')
        TT = retime(TT, 'hourly', 'mean');  spd = 24;
    else
        TT = retime(TT, 'regular', 'mean', 'TimeStep', minutes(15));  spd = 96;
    end
    TT.Load = fillmissing(TT.Load, 'linear');
    t = TT.Time;  L = TT.Load;

    % ---- Feature engineering ----
    pf(0.15, 'Building calendar and lag features...');
    Hour    = hour(t) + minute(t)/60;
    DoW     = weekday(t);
    Month   = month(t);
    DoY     = day(t, 'dayofyear');
    Weekend = double(DoW == 1 | DoW == 7);
    Holiday = double(isBelgianHoliday(t));
    HourSin = sin(2*pi*Hour/24);
    HourCos = cos(2*pi*Hour/24);

    d = spd;  s1 = d/24;
    Lag1h   = lagShift(L, s1);
    Lag2h   = lagShift(L, 2*s1);
    Lag3h   = lagShift(L, 3*s1);
    Ramp1h  = Lag1h - Lag2h;
    Lag24h  = lagShift(L, d);
    Lag48h  = lagShift(L, 2*d);
    Lag168h = lagShift(L, 7*d);
    Lag336h = lagShift(L, 14*d);
    Roll24h = movmean(Lag24h, [d-1 0]);
    Max24h  = movmax(Lag24h,  [d-1 0]);
    Min24h  = movmin(Lag24h,  [d-1 0]);

    calX = [Hour HourSin HourCos DoW Month DoY Weekend Holiday];
    calN = {'Hour','HourSin','HourCos','DayOfWeek','Month','DayOfYear','Weekend','Holiday'};
    dayX = [Lag24h Lag48h Lag168h Lag336h Roll24h Max24h Min24h];
    dayN = {'Lag24h','Lag48h','Lag168h','Lag336h','RollMean24h','RollMax24h','RollMin24h'};

    if strcmpi(o.horizon, 'Hour-ahead')
        X = [calX Lag1h Lag2h Lag3h Ramp1h dayX];
        featNames = [calN {'Lag1h','Lag2h','Lag3h','Ramp1h'} dayN];
        base = Lag1h;
    else
        X = [calX dayX];
        featNames = [calN dayN];
        base = Lag24h;
    end
    % The model learns the CHANGE from the base load, because the Belgian
    % net load after 2022 falls below anything seen in 2015-2022.
    Yd = L - base;
    ok = all(~isnan(X), 2) & ~isnan(Yd);

    % ---- Data split ----
    pf(0.25, 'Splitting data: train 2015-22, test 2023-24, predict 2025-26...');
    yr = year(t);
    iTr = ok & yr >= 2015 & yr <= 2022;
    iTe = ok & yr >= 2023 & yr <= 2024;
    iPr = ok & yr >= 2025 & yr <= 2026;
    if ~any(iTr) || ~any(iTe) || ~any(iPr)
        error('Dataset must contain data for 2015-2022, 2023-2024 and 2025-2026.');
    end

    % ---- Decision Tree ----
    pf(0.40, 'Training Decision Tree regression model...');
    DT = fitrtree(X(iTr,:), Yd(iTr), 'MinLeafSize', o.minLeaf, 'PredictorNames', featNames);

    pf(0.75, 'Predicting test and prediction sets...');
    DTte = predict(DT, X(iTe,:)) + base(iTe);
    DTpr = predict(DT, X(iPr,:)) + base(iPr);

    % ---- Results ----
    pf(0.90, 'Computing errors and metrics...');
    R.TestTable = makeResultTable(t(iTe), L(iTe), DTte);
    R.PredTable = makeResultTable(t(iPr), L(iPr), DTpr);
    R.m.te = calcMetrics(L(iTe), DTte);
    R.m.pr = calcMetrics(L(iPr), DTpr);

    mm = [R.m.te R.m.pr];
    R.Metrics = table({'Decision Tree';'Decision Tree'}, ...
        {'Test 2023-2024';'Prediction 2025-2026'}, ...
        [mm.MAE]', [mm.RMSE]', [mm.MAPE]', [mm.WAPE]', [mm.R2]', ...
        'VariableNames', {'Model','DataSet','MAE_MW','RMSE_MW','MAPE_pct','WAPE_pct','R2'});

    P = R.PredTable;
    P.YearMonth = dateshift(P.Datetime, 'start', 'month');
    Mo = groupsummary(P, 'YearMonth', 'mean', {'Actual_MW','DT_Predicted_MW','DT_AbsError_MW'});
    Mo.GroupCount = [];
    Mo.Properties.VariableNames = {'Month','Actual_MW','DT_Predicted_MW','DT_MAE_MW'};
    R.Monthly = Mo;

    R.imp = predictorImportance(DT);
    R.featNames = featNames;
    R.nTrain = sum(iTr); R.nTest = sum(iTe); R.nPred = sum(iPr);
    pf(1, 'Done.');
end

function y = lagShift(x, k)
    y = [NaN(k,1); x(1:end-k)];
end

function T = makeResultTable(tt, act, dt)
    e = act - dt;
    T = table(tt, act, dt, e, abs(e), 100*abs(e)./abs(act), ...
        'VariableNames', {'Datetime','Actual_MW','DT_Predicted_MW', ...
                          'DT_Error_MW','DT_AbsError_MW','DT_APE_pct'});
end

function m = calcMetrics(y, yhat)
    e  = y - yhat;
    nz = abs(y) > 1;
    m.MAE  = mean(abs(e));
    m.RMSE = sqrt(mean(e.^2));
    m.MAPE = mean(abs(e(nz)) ./ abs(y(nz))) * 100;
    m.WAPE = sum(abs(e)) / sum(abs(y)) * 100;
    m.R2   = 1 - sum(e.^2) / sum((y - mean(y)).^2);
end

function h = isBelgianHoliday(t)
    mo = month(t); dy = day(t); yr = year(t);
    h = (mo==1 & dy==1) | (mo==5 & dy==1) | (mo==7 & dy==21) | ...
        (mo==8 & dy==15) | (mo==11 & dy==1) | (mo==11 & dy==11) | (mo==12 & dy==25);
    dOnly = dateshift(t, 'start', 'day');
    for y = unique(yr)'
        e = easterSunday(y);
        h = h | ismember(dOnly, [e + days(1), e + days(39), e + days(50)]);
    end
end

function d = easterSunday(y)
    a = mod(y,19); b = floor(y/100); c = mod(y,100);
    d0 = floor(b/4); e = mod(b,4); f = floor((b+8)/25);
    g = floor((b-f+1)/3); h = mod(19*a+b-d0-g+15,30);
    i = floor(c/4); k = mod(c,4);
    l = mod(32+2*e+2*i-h-k,7); m = floor((a+11*h+22*l)/451);
    mon = floor((h+l-7*m+114)/31); dd = mod(h+l-7*m+114,31)+1;
    d = datetime(y, mon, dd);
end

function s = addCommas(n)
    s = regexprep(sprintf('%d', round(n)), '(\d)(?=(\d{3})+$)', '$1,');
end
