# This Python file uses the following encoding: utf-8
# @author runhey
# github https://github.com/runhey

def main() -> None:
    from PySide6.QtCore import QTimer

    from module.gui.context.add import Add
    from module.gui.context.settings import Setting
    from module.gui.context.process_manager import ProcessManager
    from module.gui.context.utils import Utils
    from module.gui.register_type.paint_image import PaintImage
    from module.gui.register_type.rule_file import RuleFile
    from module.gui.fluent_app import FluentApp
    from module.server.setting import State

    if State.deploy_config.StartOcrServer:
        from module.ocr.rpc import ensure_ocr_server_started
        ensure_ocr_server_started()

    app = FluentApp()
    add_config = Add()
    setting = Setting()
    process_manager = ProcessManager()
    utils = Utils()

    app.set_context_property(setting, 'setting')
    app.set_context_property(add_config, 'add_config')
    app.set_context_property(process_manager, 'process_manager')
    app.set_context_property(utils, 'utils')
    app.qml_register_type(PaintImage, 'PaintImage')
    app.qml_register_type(RuleFile, 'RuleFile')
    QTimer.singleShot(250, process_manager.preload_config_model)
    app.run()


if __name__ == "__main__":
    import os
    import sys

    hidden_arg_count = int(os.environ.pop("OAS_GUI_HIDDEN_ARG_COUNT", "0"))
    sys.argv.extend(os.environ.pop(f"OAS_GUI_HIDDEN_ARG_{index}", "") for index in range(hidden_arg_count))
    main()
