% SudSensor.m
%
% Reads sensor data saved by the PAMGuard SoundTrap Sensor module
% (soundtrapSensor.SudSensorBinaryStore). Each data unit holds one sample
% of the SWV sensor stream inside a SoundTrap .sud file:
%
%   magX, magY, magZ         calibrated magnetometer (uT)
%   accelX, accelY, accelZ   calibrated accelerometer (m/s^2)
%   heading, pitch, roll     sensor fusion orientation (degrees)
%
% All nine values are stored as big-endian doubles (72 bytes per record).

classdef SudSensor < pgmatlab.core.standard.StandardModule
    properties
        objectType = 1;
    end
    methods
        function obj = SudSensor(); end
        function [data, selState] = readImpl(~, fid, data, fileInfo, length, identifier, selState);

            v = fread(fid, 9, 'float64');

            data.magX = v(1);
            data.magY = v(2);
            data.magZ = v(3);

            data.accelX = v(4);
            data.accelY = v(5);
            data.accelZ = v(6);

            data.heading = v(7);
            data.pitch = v(8);
            data.roll = v(9);
        end
    end
end
