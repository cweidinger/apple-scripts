-- Enable Downtime
tell application "System Preferences"
    activate
    set current pane to pane "com.apple.preference.screentime"
    delay 2
end tell

tell application "System Events"
    tell process "System Preferences"
        -- Click on Downtime in the sidebar
        try
            click radio button "Downtime" of tab group 1 of window "Screen Time"
            delay 1
            
            -- Turn on Downtime if not already on
            set downtimeSwitch to checkbox "Turn On" of group 1 of tab group 1 of window "Screen Time"
            if value of downtimeSwitch is 0 then
                click downtimeSwitch
            end if
        end try
    end tell
end tell

-- Close System Preferences
tell application "System Preferences" to quit
