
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

        maxColumn = size(inputMatrix,2)-margin;
        maxRow = size(inputMatrix,1)-margin;
        leftColumn = 1+margin;

        sentence = lower(char(sentence));

        % Split the sentence into individual words
        words = strings(0);
        currentWord = '';
        for i = 1:length(sentence)
            letter = sentence(i);
            currentWord(end + 1) = letter;

            % If the current letter isn't a letter, or we're at end of the
            % sentence, add it to the word list and reset current word
            if ~isletter(letter) || i == length(sentence)
                words(end + 1) = string(currentWord);
                currentWord = '';
            end
        end

        % Write the words into the matrix; keep margin distance from border
        currentLine = startingPoint(1);
        cursorCoordinate = startingPoint;
        lineLength = width(inputMatrix) - (margin * 2);

        for i = 1:length(words)
            currentWord = char(words(i));
            wordLength = length(currentWord);
            remainingLineSpace = (width(inputMatrix) - margin) - (cursorCoordinate(2) - 1);

            % Move text cursor down a line if there is no space and word can fit on one line
            if wordLength <= lineLength && wordLength > remainingLineSpace
                currentLine = currentLine + 1;
                cursorCoordinate = [currentLine, leftColumn];
            end

            % Write word into the matrix
            for j = 1:wordLength
                letter = string(currentWord(j));
                spriteMatrix(cursorCoordinate(1),cursorCoordinate(2)) = alphabetDict(letter);

                % Record punctuation blank coordinates
                if letter == '_'
                    blankPositions(end + 1,:) = cursorCoordinate;
                end

                % Update cursorCoordinate
                if cursorCoordinate(2) + 1 <= maxColumn
                    % Space available still on line
                    cursorCoordinate = [currentLine, cursorCoordinate(2) + 1];
                else
                    % At edge of line, move down a line
                    currentLine = currentLine + 1;
                    cursorCoordinate = [currentLine, 1 + margin];
                end
            end

            % Safeguard against going out of bounds of matrix
            if currentLine > maxRow
                error("Sentence is too long to fit into the matrix.")
            end
        end
    end
