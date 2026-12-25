using System;
using Raven;

// The NuGet package of Raven: the library is found and loads, and makes a window (without a screen).
var desc = new RInitDesc { backend = RBackend.R_BACKEND_NULL, headless = 1 };
if (R.Rinit_ex(ref desc) == 0) throw new Exception("Rinit_ex failed");
uint window = R.Rwindow_create_from_xml("<Window Title='Hi'><Button Name='quit' Text='Quit'/></Window>");
if (R.Rwidget_find(window, "quit") == 0) throw new Exception("the button was not found");
Console.WriteLine("C#: Raven " + R.Rget_version());
R.Rshutdown();
