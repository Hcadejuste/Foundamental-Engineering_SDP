
%dispSentence Creates a sprite matrix based on the input sentence that can
%be drawn with SGE.
%   Project 5
%   Author: Matt Mitroi
%   Course: ENGR 1181
%   This function takes an input sentence and maps it to the inputMatrix using
%   the corresponding alphabetDict. The sentence will maintain margin
%   distance from the edge of the inputMatrix and an optional startingPoint
%   can be used to place the text at a specific point on the screen

    function [spriteMatrix,blankPositions] = dispSentence( ...
            alphabetDict,inputMatrix,sentence,margin,startingPoint)

        % dispSentence
        % Displays text using the professor's sprite system.
        % Also records the coordinates of punctuation blanks.

        if nargin < 4
            margin = 1;
        end

        if nargin < 5
            startingPoint = [1+margin,1+margin];
        end

        spriteMatrix = inputMatrix;
        blankPositions = zeros(0,2);

        currentLine = startingPoint(1);
        cursorCoordinate = startingPoint;

        maxColumn = size(inputMatrix,2)-margin;
        maxRow = size(inputMatrix,1)-margin;
        leftColumn = 1+margin;

        sentence = lower(char(sentence));

        % Map the sentence into the sprite matrix
        for i = 1:length(sentence)

            letter = sentence(i);

            % Start a new line when necessary
            if cursorCoordinate(2) > maxColumn
                currentLine = currentLine+1;
                cursorCoordinate = [currentLine,leftColumn];

                % Skip a space at the beginning of a line
                if letter == ' '
                    continue;
                end
            end

            % Prevent writing outside the matrix
            if currentLine > maxRow
                error('Sentence is too long for the matrix.');
            end

            % Find the sprite for the current character
            key = string(letter);

            if ~isKey(alphabetDict,key)
                error('No sprite exists for: %s',letter);
            end

            spriteMatrix(cursorCoordinate(1), ...
                cursorCoordinate(2)) = alphabetDict(key);

            % Record punctuation blank coordinates
            if letter == '_'
                blankPositions(end+1,:) = cursorCoordinate;
            end

            % Move cursor to next column
            cursorCoordinate(2) = cursorCoordinate(2)+1;

        end

    end
