-- Disaster-Relief Search Robot — BubbleRob control script
-- Built on top of CoppeliaSim's BubbleRob tutorial base script.
-- Modifications: added two proximity sensors (survivor detection + rear obstacle avoidance)
-- and their associated reactive control logic.

sim=require'sim'
simUI=require'simUI'

function sysCall_init()
         
    -- This is executed exactly once, the first time this script is executed
    bubbleRobBase=sim.getObject('..') -- this is bubbleRob's handle
    leftMotor=sim.getObject("../leftMotor") -- Handle of the left motor
    rightMotor=sim.getObject("../rightMotor") -- Handle of the right motor
    noseSensor=sim.getObject("../sensingNose") -- Handle of the original proximity sensor

    -- Added: survivor detection sensor
    num_To_Detect = 0
    noseSensor_To_Detect=sim.getObjectHandle("sensingNose_To_Detect") -- Handle of the first added proximity sensor

    -- Added: rear obstacle-avoidance sensor
    noseSensorBack=sim.getObject("../sensingNoseBack") -- Handle of the second added proximity sensor

    minMaxSpeed={50*math.pi/180,300*math.pi/180} -- Min and max speeds for each motor
    backUntilTime=-1 -- Tells whether bubbleRob is in forward or backward mode
    robotCollection=sim.createCollection(0)
    sim.addItemToCollection(robotCollection,sim.handle_tree,bubbleRobBase,0)
    distanceSegment=sim.addDrawingObject(sim.drawing_lines,4,0,-1,1,{0,1,0})
    robotTrace=sim.addDrawingObject(sim.drawing_linestrip+sim.drawing_cyclic,2,0,-1,200,{1,1,0},nil,nil,{1,1,0})
    graph=sim.getObject('../graph')
    --sim.destroyGraphCurve(graph,-1)
    distStream=sim.addGraphStream(graph,'bubbleRob clearance','m',0,{1,0,0})
    -- Create the custom UI:
    xml = '<ui title="'..sim.getObjectAlias(bubbleRobBase,1)..' speed" closeable="false" resizable="false" activate="false">'..[[
                <hslider minimum="0" maximum="100" on-change="speedChange_callback" id="1"/>
            <label text="" style="* {margin-left: 300px;}"/>
        </ui>
        ]]
    ui=simUI.create(xml)
    speed=(minMaxSpeed[1]+minMaxSpeed[2])*0.5
    simUI.setSliderValue(ui,1,100*(speed-minMaxSpeed[1])/(minMaxSpeed[2]-minMaxSpeed[1]))
    
end

function sysCall_sensing()
    local result,distData=sim.checkDistance(robotCollection,sim.handle_all)
    if result>0 then
        sim.addDrawingObjectItem(distanceSegment,nil)
        sim.addDrawingObjectItem(distanceSegment,distData)
        sim.setGraphStreamValue(graph,distStream,distData[7])
    end
    local p=sim.getObjectPosition(bubbleRobBase)
    sim.addDrawingObjectItem(robotTrace,p)
end 

function speedChange_callback(ui,id,newVal)
    speed=minMaxSpeed[1]+(minMaxSpeed[2]-minMaxSpeed[1])*newVal/100
end

function sysCall_actuation() 
    result=sim.readProximitySensor(noseSensor) -- Read the front proximity sensor
    -- If we detected something, we set the backward mode:
    if (result>0) then backUntilTime=sim.getSimulationTime()+8 end 

    if (backUntilTime<sim.getSimulationTime()) then
        -- When in forward mode, we simply move forward at the desired speed
        sim.setJointTargetVelocity(leftMotor,speed)
        sim.setJointTargetVelocity(rightMotor,speed)
    else
        -- When in backward mode, we simply backup in a curve at reduced speed
        sim.setJointTargetVelocity(leftMotor,-speed/2)
        sim.setJointTargetVelocity(rightMotor,-speed/8)
    end

    -- Added: survivor detection logic
    local result_To_Detect,distance,detectedPoint,detectedObjectHandle=sim.readProximitySensor(noseSensor_To_Detect)
    if (result_To_Detect>0) then     
        if detectedObjectHandle then 
            if sim.getObjectAlias(detectedObjectHandle) == 'Cylinder_To_Detect' then 
                num_To_Detect =  num_To_Detect + 1 
                print("Cylinder we want is detected!: Num: " .. tostring(num_To_Detect) .." - " .. tostring(sim.getObjectAlias(detectedObjectHandle))) 
                sim.setObjectColor(noseSensor_To_Detect,0,sim.colorcomponent_ambient_diffuse,{0,1,0})
            end 
        end 
    else 
        sim.setObjectColor(noseSensor_To_Detect,0,sim.colorcomponent_ambient_diffuse,{0,0,1})
    end

    -- Added: rear obstacle-avoidance logic (cuts a reverse maneuver short if something is detected close behind)
    if (backUntilTime>=sim.getSimulationTime()) then
        local timeLeft = backUntilTime - sim.getSimulationTime()
        if timeLeft < 5 then
            local resultBack = sim.readProximitySensor(noseSensorBack)
            if (resultBack > 0) then
                backUntilTime = sim.getSimulationTime()
            end
        end
    end
end

function sysCall_cleanup() 
    simUI.destroy(ui)
end
