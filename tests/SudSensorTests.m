% Tests for the SoundTrap Sensor module (pgmatlab.core.modules.processing.SudSensor).
%
% The test data was recorded with the PAMGuard SoundTrap Sensor module
% (soundtrapSensor.SudSensorBinaryStore, module version 1). The .pgdf holds the
% first 200 data units of an hour long file (truncated to keep the repository
% small); the .pgdx is the index file written alongside the original hour.

classdef SudSensorTests < matlab.unittest.TestCase
    properties
        resourcesFolder = 'testing-resources'; % inside root
            dataFolder = 'data'; % inside resources
        codeFolder = 'pgmatlab'; % inside root

        rootDir;
        dataDir;
        codeDir;

        pgdfFile;
        pgdxFile;
    end

    properties (Constant)
        nData = 200;
        firstUID = 2000001;
        lastUID = 2000200;
        % first data unit in the file
        firstMillis = 1728086402096;
        firstValues = [11.1, 10.5, 43.2, ...             % magX, magY, magZ
                       2.5105024, -157.5340256, 34.519408, ...  % accelX, accelY, accelZ
                       -0.931829139501, 0.736237904406, -8.70808828572]; % heading, pitch, roll
    end

    methods
        function obj = SudSensorTests()
            obj.rootDir = fileparts(pwd); % assumes running tests from within the tests folder
            obj.dataDir = fullfile(obj.rootDir, obj.resourcesFolder, obj.dataFolder);
            obj.codeDir = fullfile(obj.rootDir, obj.codeFolder);
            addpath(obj.codeDir);

            obj.pgdfFile = fullfile(obj.dataDir, 'processing', 'sudsensor', 'sudsensor_v1_test1.pgdf');
            obj.pgdxFile = fullfile(obj.dataDir, 'processing', 'sudsensor', 'sudsensor_v1_test1.pgdx');
        end
    end

    methods (Test)
        function testFileHeader(testCase)
            [~, fileInfo] = pgmatlab.loadPamguardBinaryFile(testCase.pgdfFile);

            testCase.verifyEqual(fileInfo.fileHeader.moduleType, 'SoundTrap Sensor');
            testCase.verifyEqual(fileInfo.fileHeader.streamName, 'SudSensorData');
            testCase.verifyEqual(fileInfo.moduleHeader.version, 1);
            testCase.verifyEqual(fileInfo.fileFooter.nObjects, testCase.nData);
            testCase.verifyEqual(fileInfo.fileFooter.highestUID, testCase.lastUID);
        end

        function testLoadAll(testCase)
            data = pgmatlab.loadPamguardBinaryFile(testCase.pgdfFile);

            testCase.verifyNumElements(data, testCase.nData);
            testCase.verifyEqual([data.UID], testCase.firstUID:testCase.lastUID);

            % the nine sensor values of the first data unit
            first = [data(1).magX, data(1).magY, data(1).magZ, ...
                     data(1).accelX, data(1).accelY, data(1).accelZ, ...
                     data(1).heading, data(1).pitch, data(1).roll];
            testCase.verifyEqual(first, testCase.firstValues, 'AbsTol', 1e-9);

            testCase.verifyEqual(data(1).millis, testCase.firstMillis);
            testCase.verifyEqual(data(1).date, pgmatlab.utils.millisToDateNum(testCase.firstMillis));

            % data are in time order and every unit has all nine values
            testCase.verifyTrue(all(diff([data.millis]) > 0));
            testCase.verifyNumElements([data.heading], testCase.nData);
            testCase.verifyNumElements([data.pitch], testCase.nData);
            testCase.verifyNumElements([data.roll], testCase.nData);
            testCase.verifyNumElements([data.magZ], testCase.nData);
            testCase.verifyNumElements([data.accelZ], testCase.nData);

            % orientation angles are in the ranges produced by the sensor fusion
            testCase.verifyTrue(all(abs([data.heading]) <= 180));
            testCase.verifyTrue(all(abs([data.pitch]) <= 90));
            testCase.verifyTrue(all(abs([data.roll]) <= 180));
        end

        function testUidRange(testCase)
            data = pgmatlab.loadPamguardBinaryFile(testCase.pgdfFile, ...
                'uidrange', [testCase.firstUID + 4, testCase.firstUID + 9], 'sorted', 1);

            testCase.verifyNumElements(data, 6);
            testCase.verifyEqual([data.UID], (testCase.firstUID + 4):(testCase.firstUID + 9));
        end

        function testTimeRange(testCase)
            % the units are 100 ms apart, so this range holds the first ten
            startTime = pgmatlab.utils.millisToDateNum(testCase.firstMillis);
            endTime = pgmatlab.utils.millisToDateNum(testCase.firstMillis + 900);
            data = pgmatlab.loadPamguardBinaryFile(testCase.pgdfFile, ...
                'timerange', [startTime endTime], 'sorted', 1);

            testCase.verifyNumElements(data, 10);
            testCase.verifyEqual([data.UID], testCase.firstUID:(testCase.firstUID + 9));
        end

        function testIndexFile(testCase)
            % datagrams are skipped, but the index file must still be recognised
            [data, fileInfo] = pgmatlab.loadPamguardBinaryFile(testCase.pgdxFile);

            testCase.verifyEmpty(data);
            testCase.verifyEqual(fileInfo.fileHeader.moduleType, 'SoundTrap Sensor');
            testCase.verifyEqual(fileInfo.fileHeader.streamName, 'SudSensorData');
            testCase.verifyTrue(isfield(fileInfo, 'fileFooter'));
        end
    end
end
