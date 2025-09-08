-- Enable Screen Time Downtime Script (Universal Version)
-- This script checks if Screen Time's Downtime is enabled and turns it on if it's off.
-- It will only run between 9:15 PM and 5:00 AM.
-- It is now compatible with both older macOS (using "System Preferences") and
-- modern macOS (Ventura and later, using "System Settings").

on log_message(message)
	log "Downtime Script: " & message
end log_message

log_message("Starting script run.")

-- ==> TIME CHECK <==
-- Only run the script between 9:15 PM and 5:00 AM.
set currentTime to current date
set currentHours to hours of currentTime
set currentMinutes to minutes of currentTime
set totalMinutes to currentHours * 60 + currentMinutes

-- Start time: 9:15 PM (21:15) = 1275 minutes
-- End time: 5:00 AM = 300 minutes
set startTime to 21 * 60 + 15
set endTime to 5 * 60

if totalMinutes < startTime and totalMinutes > endTime then
	log_message("Current time is outside the 9:15 PM - 5:00 AM window. Exiting.")
	return
else
	log_message("Current time is within the Downtime window. Proceeding.")
end if


-- ==> VERSION CHECK <==
-- Determine the correct application name based on the macOS version.
set osVersionString to do shell script "sw_vers -productVersion"
set settingsAppName to "System Settings"
if osVersionString starts with "10." or osVersionString starts with "11." or osVersionString starts with "12." then
	set settingsAppName to "System Preferences"
end if
log_message("Detected macOS version: " & osVersionString & ". Using app: " & settingsAppName)


-- Bring the correct settings application to the front.
try
	tell application settingsAppName
		activate
	end tell
on error errMsg
	log_message("Error: Could not activate " & settingsAppName & ". " & errMsg)
	return
end try

-- A short delay to allow the application to fully launch and become responsive.
delay 2

tell application "System Events"
	tell process settingsAppName
		
		-- Defensive check to ensure the main window is present.
		if not (window 1 exists) then
			my log_message("Error: " & settingsAppName & " main window not found.")
			return
		end if
		
		try
			-- ==> NAVIGATION LOGIC <==
			-- The navigation path is different depending on the app.
			if settingsAppName is "System Settings" then
				-- Logic for macOS Ventura and later
				my log_message("Navigating to Screen Time (System Settings)...")
				select row 13 of outline 1 of scroll area 1 of group 1 of splitter group 1 of window 1
			else
				-- Logic for macOS Monterey and earlier
				my log_message("Checking current System Preferences window...")
				if name of window 1 is not "Screen Time" then
					my log_message("On main window. Clicking 'Screen Time' icon.")
					-- The icons are inside a scroll area, not direct children of the window.
					click button "Screen Time" of scroll area 1 of window 1
					delay 2
				else
					my log_message("Already on 'Screen Time' pane. Skipping navigation.")
				end if
			end if
			
			delay 2
			
			-- ==> INTERACTION LOGIC <==
			-- The UI for enabling Downtime is completely different between versions.
			
			if settingsAppName is "System Settings" then
				-- Logic for Ventura+: Clicks "Downtime", interacts with a pop-up sheet.
				my log_message("Accessing Downtime settings (Ventura+ style)...")
				click button "Downtime" of group 1 of scroll area 1 of group 1 of group 2 of splitter group 1 of window "Screen Time"
				
				delay 1
				
				set downtimeSwitch to checkbox "Downtime" of sheet 1 of window "Screen Time"
				set switchValue to value of downtimeSwitch
				
				if switchValue is 0 then
					my log_message("Downtime is OFF. Turning it back ON.")
					click downtimeSwitch
					my log_message("Downtime has been re-enabled.")
				else
					my log_message("Downtime is already ON. No action needed.")
				end if
				
				click button "Done" of sheet 1 of window "Screen Time"
			else
				-- Logic for Monterey and earlier: Selects sidebar item, clicks "Turn On..." button in main pane.
				my log_message("Accessing Downtime settings (Monterey- style)...")
				
				-- Using 'select' is more reliable for table rows than 'click'.
				my log_message("Selecting 'Downtime' from the sidebar...")
				select (first row of table 1 of scroll area 1 of window "Screen Time" whose name of UI element 1 is "Downtime")
				delay 2 -- Allow pane to load
				
				-- Check for the "Turn on Downtime" button, which indicates Downtime is off.
				-- The UI dump confirmed the button name does not have an ellipsis.
				if button "Turn on Downtime" of group 1 of window "Screen Time" exists then
					my log_message("Downtime is OFF. Clicking 'Turn on Downtime'.")
					click button "Turn on Downtime" of group 1 of window "Screen Time"
					my log_message("Downtime has been re-enabled.")
				else
					my log_message("Downtime is already ON (no 'Turn on Downtime' button found).")
				end if
			end if
			
		on error errMsg
			my log_message("An error occurred during UI scripting: " & errMsg)
		end try
	end tell
end tell

-- Quit the settings application to clean up.
-- Added a 'try' block in case the app is already closed.
try
	log_message("Closing " & settingsAppName & ".")
	tell application settingsAppName
		quit
	end tell
end try

log_message("Script run finished.")

