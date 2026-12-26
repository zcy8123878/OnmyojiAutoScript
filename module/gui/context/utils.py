# This Python file uses the following encoding: utf-8
# @author runhey
# github https://github.com/runhey
import os
from datetime import datetime

from PySide6.QtCore import QObject, Slot
from pywintypes import error as Win32Error
from win32con import GA_ROOT
from win32gui import (GetAncestor, GetClassName, GetCursorPos, GetDesktopWindow,
                      GetWindowText, IsWindowVisible, WindowFromPoint)
from win32process import GetWindowThreadProcessId

from module.logger import logger


class Utils(QObject):

    def __init__(self) -> None:
        super(Utils, self).__init__()

    @Slot(result="QString")
    def current_datetime(self) -> str:
        """
        获取当前的时间
        :return:
        """
        return datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    @Slot(result="QVariantMap")
    def window_under_cursor(self) -> dict[str, str]:
        try:
            hit = WindowFromPoint(GetCursorPos())
            if not hit:
                return {}

            # The configured handle is the root of the emulator's window tree.
            hwnd = GetAncestor(hit, GA_ROOT)
            if not hwnd or hwnd == GetDesktopWindow() or not IsWindowVisible(hwnd):
                return {}
            if GetWindowThreadProcessId(hwnd)[1] == os.getpid():
                return {}
            if GetClassName(hwnd) in {'Progman', 'WorkerW', 'Shell_TrayWnd', 'Shell_SecondaryTrayWnd'}:
                return {}

            return {'handle': str(hwnd), 'title': GetWindowText(hwnd)}
        except Win32Error:
            # A window can disappear between the hit test and reading its details.
            return {}

    @Slot(str, str, str, result="QString")
    def test_notify(self, _config: str, title: str, content: str) -> bool:
        from module.notify.notify import Notifier
        try:
            notifier = Notifier(_config, True)
            if notifier.push(title=title, content=content):
                return "true"
            else:
                return "false"
        except Exception as e:
            logger.exception(e)
            return "false"



if __name__ == "__main__":
    u = Utils()
    print(u.current_datetime())
