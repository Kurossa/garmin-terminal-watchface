import Toybox.Application;
import Toybox.WatchUi;

class TerminalApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [ new TerminalView() ];
    }
}
