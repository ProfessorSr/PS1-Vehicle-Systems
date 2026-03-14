local ClientAudio = {}

function ClientAudio.getRules()
	return {
		{Type = "StateLoop", State = "AlarmTriggered", Sound = "AlarmSiren"},
	}
end

return ClientAudio
