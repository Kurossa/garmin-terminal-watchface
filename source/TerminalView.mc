import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class TerminalView extends WatchUi.WatchFace {
    // Muted terminal green: deliberately softer than the vivid reference green.
    const GREEN = 0x78B878;
    const WHITE = 0xEEEEEE;
    const GREY = 0xA7A7A7;
    const BLACK = 0x000000;

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        dc.setColor(WHITE, BLACK);
        dc.clear();

        var header = "garmin$ fenix 7 pro";
        var headerWidth = dc.getTextWidthInPixels(header, Graphics.FONT_SMALL);
        var hx = (w - headerWidth) / 2;
        // Split header to color only "garmin$" green.
        var greenPart = "garmin$";
        var greenWidth = dc.getTextWidthInPixels(greenPart, Graphics.FONT_SMALL);
        dc.drawText(hx, 13, Graphics.FONT_SMALL, greenPart, GREEN);
        dc.drawText(hx + greenWidth + 5, 13, Graphics.FONT_SMALL, "fenix 7 pro", WHITE);

        var clock = System.getClockTime();
        var hh = clock.hour.format("%02d");
        var mm = clock.min.format("%02d");
        var ss = clock.sec.format("%02d");
        var timeText = hh + ":" + mm;
        var timeWidth = dc.getTextWidthInPixels(timeText, Graphics.FONT_NUMBER_HOT);
        dc.drawText(cx - timeWidth / 2 - 8, 39, Graphics.FONT_NUMBER_HOT, timeText, WHITE);
        dc.drawText(cx + timeWidth / 2 + 1, 84, Graphics.FONT_SMALL, ":" + ss, GREY);

        var date = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var dateText = weekday(date) + " " + date.day.format("%02d") + " " + month(date);
        dc.drawText(31, 112, Graphics.FONT_MEDIUM, dateText, GREY);

        var info = ActivityMonitor.getInfo();
        var stats = System.getSystemStats();
        var rows = [
            getRow(Application.Properties.getValue("row1"), info, stats),
            getRow(Application.Properties.getValue("row2"), info, stats),
            getRow(Application.Properties.getValue("row3"), info, stats),
            getRow(Application.Properties.getValue("row4"), info, stats),
            getRow(Application.Properties.getValue("row5"), info, stats),
            getRow(Application.Properties.getValue("row6"), info, stats)
        ];
        var y = 128;
        for (var i = 0; i < rows.size(); i++) {
            if (rows[i] != null) {
                drawRow(dc, rows[i], 31, y, w - 42);
                y += 18;
            }
        }

        // A small terminal prompt anchors the design, as in the reference.
        dc.drawText(78, h - 25, Graphics.FONT_SMALL, "~$", GREEN);
        dc.drawText(126, h - 25, Graphics.FONT_SMALL, "bt", GREY);
        dc.drawText(169, h - 25, Graphics.FONT_SMALL, "fenix", WHITE);
    }

    function drawRow(dc, row, x, y, maxWidth) {
        var label = row[0];
        var value = row[1];
        var progress = row[2];
        dc.drawText(x, y, Graphics.FONT_SMALL, label, GREY);
        var valueX = x + 88;
        dc.drawText(valueX, y, Graphics.FONT_SMALL, value, WHITE);
        if (progress != null) {
            var barX = valueX + dc.getTextWidthInPixels(value, Graphics.FONT_SMALL) + 10;
            var bar = progressBar(progress, 8);
            dc.drawText(barX, y, Graphics.FONT_SMALL, "[" + bar + "]", GREEN);
        }
    }

    function getRow(key, info, stats) {
        if (key == null || key == "off") { return null; }
        if (key == "hr") {
            var hr = latestHeartRate();
            return ["hr", hr == null ? "-- bpm" : hr.toString() + " bpm", null];
        }
        if (key == "steps") {
            var steps = info.steps == null ? 0 : info.steps;
            var goal = info.stepGoal == null || info.stepGoal == 0 ? 10000 : info.stepGoal;
            return ["steps", steps.format("%,d"), percent(steps, goal)];
        }
        if (key == "batt") {
            var b = stats.battery;
            return ["batt", b.format("%.0f") + "%", b];
        }
        if (key == "stress") {
            var stress = info.stressScore == null ? 0 : info.stressScore;
            return ["stress", stress.toString(), stress];
        }
        if (key == "cal") {
            return ["cal", info.calories == null ? "-- kcal" : info.calories.toString() + " kcal", null];
        }
        if (key == "dist") {
            var km = info.distance == null ? 0.0 : info.distance / 100000.0;
            return ["dist", km.format("%.2f") + " km", null];
        }
        if (key == "floors") {
            var floors = info.floorsClimbed == null ? 0 : info.floorsClimbed;
            var fg = info.floorsClimbedGoal == null || info.floorsClimbedGoal == 0 ? 10 : info.floorsClimbedGoal;
            return ["floors", floors.toString(), percent(floors, fg)];
        }
        if (key == "days") {
            return ["batt", stats.batteryInDays == null ? "-- d" : stats.batteryInDays.format("%.0f") + "d", null];
        }
        return null;
    }

    function latestHeartRate() {
        try {
            var it = ActivityMonitor.getHeartRateHistory(5, true);
            var sample = it.next();
            if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
                return sample.heartRate;
            }
        } catch (e) { }
        return null;
    }

    function percent(value, goal) {
        if (goal <= 0) { return 0; }
        var p = value * 100 / goal;
        return p > 100 ? 100 : p;
    }

    function progressBar(p, width) {
        var filled = Math.floor(p * width / 100);
        var s = "";
        for (var i = 0; i < width; i++) {
            s += i < filled ? "#" : "-";
        }
        return s;
    }

    function weekday(d) {
        var names = ["sun", "mon", "tue", "wed", "thu", "fri", "sat"];
        return names[d.weekday];
    }

    function month(d) {
        var names = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"];
        return names[d.month - 1];
    }
}
