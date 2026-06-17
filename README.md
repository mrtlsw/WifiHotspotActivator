__What It Does__  
Ever get frustrated when Windows 11 grays out your Mobile Hotspot button just because it decides you don't have internet? This PowerShell script fixes that. It talks directly to the background Windows tethering API to force your hotspot on, completely ignoring the usual internet checks. So no more "No Internet" Message to block turning on the wifi.

__How to Use It__  
Using it is super straightforward. Just run the script (or double-click your shortcut), and it will automatically ask for the Admin rights it needs. You'll get a simple text menu: type 1 to turn the hotspot on, 2 to shut it off, 3 to check if it's running and see how many devices are connected, or 4 to quit. 

  __Just a heads up__: the script broadcasts using whatever Wi-Fi name, password, and band (like 2.4 GHz) you last set up in your normal Windows settings. if you don't have access to wifi hotspot setting because of "No Internet" message just use the script to turn it on and then configure its parameters in windows settings
