"""The wheel of Raven, installed: the library loads and makes a window (without a screen)."""
import raven as r

desc = r.RInitDesc()
desc.backend = r.R_BACKEND_NULL
desc.headless = 1
assert r.Rinit_ex(desc), "Rinit_ex failed"
window = r.Rwindow_create_from_xml("<Window Title='Hi'><Button Name='quit' Text='Quit'/></Window>")
assert r.Rwidget_find(window, "quit"), "the button was not found"
print("Python: Raven", r.Rget_version(), r.__file__)
r.Rshutdown()
