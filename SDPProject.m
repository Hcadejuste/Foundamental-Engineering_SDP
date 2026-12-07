% SDP Project - Punctuation Practice
% Matt Mitroi and Hans Cadejuste
 %% Course: ENGR 1181
 % This is the main program of our project. and also where we will call and implement all
 % the important function we created in other file. 

clc;
clear;

SCENE_WIDTH = 22;
SCENE_HEIGHT = 11;
BG_COLOR = [25, 30, 45];
MARGIN = 1;
BUTTON_BG = 169;

% Set up scene
gameScene = simpleGameEngine("punctuation_retro_pack.png",16,16,2,BG_COLOR);
sceneMatrix = ones(SCENE_HEIGHT,SCENE_WIDTH);
bgMatrix = ones(SCENE_HEIGHT,SCENE_WIDTH);

% Every letter and its corresponding sprite number
alphabet = ["a","b","c","d","e","f","g","h", ...
    "i","j","k","l","m","n","o","p", ...
    "q","r","s","t","u","v","w","x", ...
    "y","z",",",".","?","!"," ", ...
    ";",":","'","""","-","(",")","_"];

alphabetSprites = [980,981,982,983,984,985, ...
    986,987,988,989,990,991,992,1012, ...
    1013,1014,1015,1016,1017,1018, ...
    1019,1020,1021,1022,1023,1024, ...
    958,959,822,820,1, ...
    1025,1026,1027,1028,1029,1030,1031,1032];

alphabetDict = dictionary(alphabet,alphabetSprites);

% Set up difficulty screen
gameState = "selectingDifficulty";

difficulties = ["easy","medium","difficult"];
selectedDifficulty = "easy";

sceneMatrix = dispSentence(alphabetDict,sceneMatrix,'punctuation practice',MARGIN);
sceneMatrix = dispSentence(alphabetDict,sceneMatrix,'select a difficulty',MARGIN,[3+MARGIN,1+MARGIN]);

% Create difficulty buttons
for i = 1:length(difficulties)
    difficulty = difficulties(i);
    wordStart = [4 + i*2,2];
    sceneMatrix = dispSentence(alphabetDict,sceneMatrix,difficulty,MARGIN,wordStart);
    bgMatrix(wordStart(1),wordStart(2):wordStart(2)+strlength(difficulty)-1) = BUTTON_BG;
end

drawScene(gameScene, bgMatrix, sceneMatrix);

% Difficulty select
while gameState == "selectingDifficulty"
    [clickRow,clickCol,mouseButton] = getMouseInput(gameScene);

    if mouseButton == 1
        for i = 1:length(difficulties)
            difficulty = difficulties(i);
            buttonStart = [4 + i*2, 1 + MARGIN];
            buttonEnd = [4 + i*2, MARGIN + strlength(difficulty)];

            if clickRow == buttonStart(1) && ...
                    clickCol >= buttonStart(2) && ...
                    clickCol <= buttonEnd(2)

                % Save the difficulty selected by the player
                selectedDifficulty = difficulty;

                % Start the game
                gameState = "inProgress";
                break;
            end
        end
    end
end


% Game statistics
score = 0;
questionsPlayed = 0;
totalCorrectAnswers = 0;
totalPossibleAnswers = 0;
MAX_QUESTIONS = 10;


gameState = "inProgress";

% Punctuation choices
punctuation = [".",",","?","!",";",":", ...
               """","'","-","(",")"];

punctuationNames = ["period","comma","question", ...
    "exclaim","semi","colon","quote","apost", ...
    "hyphen","open","close"];

% Increase the scene dimensions for longer sentences
SCENE_WIDTH = 38;
SCENE_HEIGHT = 16;

while gameState == "inProgress"

    % Generate a question
    [sentence,correctAnswers,explanations] = ...
        generateSentence(selectedDifficulty);

    % Set up matrices
    sceneMatrix = ones(SCENE_HEIGHT,SCENE_WIDTH);
    bgMatrix = ones(SCENE_HEIGHT,SCENE_WIDTH);

    % Display question and record punctuation blanks
    [sceneMatrix,blankPositions] = dispSentence( ...
        alphabetDict,sceneMatrix,sentence,MARGIN,[2,2]);

    numberOfBlanks = size(blankPositions,1);
    playerAnswers = strings(1,numberOfBlanks);

    % Highlight the punctuation blanks
    for i = 1:numberOfBlanks
        r = blankPositions(i,1);
        c = blankPositions(i,2);
        bgMatrix(r,c) = BUTTON_BG;
    end

    % Draw Submit button
    submit = 'submit';
    submitStart = [SCENE_HEIGHT-2,2];

    sceneMatrix = dispSentence(alphabetDict, ...
        sceneMatrix,submit,MARGIN,submitStart);

    bgMatrix(submitStart(1), ...
        submitStart(2):submitStart(2)+length(submit)-1) ...
        = BUTTON_BG;

    drawScene(gameScene,bgMatrix,sceneMatrix);

    % Remove any text from the previous screen
    delete(findall(gameScene.my_figure,'Tag','GameText'));

    % Display numerical score
    ax = ancestor(gameScene.my_image,'axes');
    hold(ax,'on');

    text(ax,35,370,['Score: ' num2str(score)], ...
        'FontSize',14, ...
        'FontWeight','bold', ...
        'Color','white', ...
        'Tag','GameText');

    hold(ax,'off');

    questionFinished = false;

    while ~questionFinished

        [clickRow,clickCol,mouseButton] = ...
            getMouseInput(gameScene);

        if mouseButton ~= 1
            continue;
        end

        % Check whether Submit was clicked
        onSubmit = clickRow == submitStart(1) && ...
            clickCol >= submitStart(2) && ...
            clickCol < submitStart(2)+length(submit);

        if onSubmit

            % Check all blanks have answers
            if any(playerAnswers == "")
                % Display warning directly in the game
                delete(findall(gameScene.my_figure,'Tag','GameText'));

                ax = ancestor(gameScene.my_image,'axes');
                hold(ax,'on');

                text(ax,35,335,'Complete every blank first!', ...
                    'FontSize',14, ...
                    'FontWeight','bold', ...
                    'Color',[1 0.3 0.3], ...
                    'Tag','GameText');

                hold(ax,'off');
                continue;
            end

            questionsPlayed = questionsPlayed + 1;

            % Calculate points earned for this question
            [pointsEarned,correctCount] = calculateScore( ...
                playerAnswers,correctAnswers);

            % Update cumulative score
            score = score + pointsEarned;

            totalCorrectAnswers = totalCorrectAnswers + correctCount;
            totalPossibleAnswers = totalPossibleAnswers + numberOfBlanks;

            % Compare every answer
            correct = true;

            for i = 1:numberOfBlanks
                if playerAnswers(i) ~= string(correctAnswers{i})
                    correct = false;
                end
            end

            if correct
                fprintf('\nCongratulations!\n');
                fprintf('You answered every blank correctly.\n');
            else
                fprintf('\nYour answer is incorrect.\n');
                fprintf('Here are the corrections:\n\n');

                for i = 1:numberOfBlanks
                    expected = string(correctAnswers{i});
                    actual = playerAnswers(i);

                    if actual == expected
                        fprintf('Blank %d: Correct (%s)\n', ...
                            i,actual);
                    else
                        fprintf('Blank %d: Incorrect\n',i);
                        fprintf('Your answer: %s\n',actual);
                        fprintf('Correct answer: %s\n',expected);
                        fprintf('Explanation: %s\n\n', ...
                            explanations{i});
                    end
                end
            end

            % Show feedback in the game
            feedbackMatrix = ones(SCENE_HEIGHT,SCENE_WIDTH);
            feedbackBG = ones(SCENE_HEIGHT,SCENE_WIDTH);

            if correct
                feedbackText = 'congratulations';
            else
                feedbackText = 'review your answers';
            end

            feedbackMatrix = dispSentence( ...
                alphabetDict,feedbackMatrix,feedbackText, ...
                MARGIN,[2,2]);

            drawScene(gameScene,feedbackBG,feedbackMatrix);

            % Remove old text from previous screen
            delete(findall(gameScene.my_figure,'Tag','GameText'));

            ax = ancestor(gameScene.my_image,'axes');
            hold(ax,'on');

            % Display points earned
            text(ax,35,150, ...
                ['Points earned: ' num2str(pointsEarned)], ...
                'FontSize',15, ...
                'FontWeight','bold', ...
                'Color','white', ...
                'Tag','GameText');

            % Display total score
            text(ax,35,210, ...
                ['Total score: ' num2str(score)], ...
                'FontSize',15, ...
                'FontWeight','bold', ...
                'Color','white', ...
                'Tag','GameText');

            hold(ax,'off');

            % Show explanations, one per blank
            for i = 1:numberOfBlanks

                explanationMatrix = ones( ...
                    SCENE_HEIGHT,SCENE_WIDTH);

                answerText = ['correct mark ',correctAnswers{i}];

                explanationMatrix = dispSentence( ...
                    alphabetDict,explanationMatrix, ...
                    answerText,MARGIN,[2,2]);

                explanationMatrix = dispSentence( ...
                    alphabetDict,explanationMatrix, ...
                    explanations{i},MARGIN,[4,2]);

                explanationMatrix = dispSentence( ...
                    alphabetDict,explanationMatrix, ...
                    'click to continue',MARGIN,[14,2]);

                % Highlight the "click to continue" button
                explanationBG = ones(SCENE_HEIGHT,SCENE_WIDTH);
                explanationBG(14,2:18) = BUTTON_BG;

                drawScene(gameScene, ...
                    explanationBG, ...
                    explanationMatrix);

                % Remove text from the previous screen
                delete(findall(gameScene.my_figure,'Tag','GameText'));

                ax = ancestor(gameScene.my_image,'axes');
                hold(ax,'on');

                % Determine whether the player's answer was correct
                if playerAnswers(i) == string(correctAnswers{i})
                    resultMessage = 'Correct!';
                    resultColor = [0.2 0.9 0.3];
                else
                    resultMessage = 'Incorrect!';
                    resultColor = [1 0.3 0.3];
                end

                % Display feedback
                text(ax,35,280,resultMessage, ...
                    'FontSize',16, ...
                    'FontWeight','bold', ...
                    'Color',resultColor, ...
                    'Tag','GameText');

                % Display selected and correct punctuation in readable light text
                text(ax,35,320, ...
                    ['Your answer: ' char(playerAnswers(i))], ...
                    'FontSize',14, ...
                    'Color',[0.85 0.90 1], ...
                    'Tag','GameText');

                text(ax,35,355, ...
                    ['Correct answer: ' char(correctAnswers{i})], ...
                    'FontSize',14, ...
                    'Color','white', ...
                    'Tag','GameText');

                hold(ax,'off');

                getMouseInput(gameScene);

            end

            questionFinished = true;

        else

            % Determine whether player clicked a blank
            selectedBlank = 0;

            for i = 1:numberOfBlanks
                if clickRow == blankPositions(i,1) && ...
                   clickCol == blankPositions(i,2)
                    selectedBlank = i;
                    break;
                end
            end

            if selectedBlank == 0
                continue;
            end

            % Display punctuation menu
            menuMatrix = ones(SCENE_HEIGHT,SCENE_WIDTH);
            menuBG = ones(SCENE_HEIGHT,SCENE_WIDTH);

            menuMatrix = dispSentence(alphabetDict, ...
                menuMatrix,'choose punctuation',MARGIN,[2,2]);

            optionPositions = zeros(length(punctuation),2);

            for i = 1:length(punctuation)

                % Three options per row, with enough horizontal space
                optionRow = 5+floor((i-1)/3)*2;
                optionCol = 2+mod(i-1,3)*12;

                optionPositions(i,:) = [optionRow,optionCol];

                % Display punctuation name and its symbol
                optionName = char(punctuationNames(i));
                optionSymbol = char(punctuation(i));

                % Example: comma (,)
                optionText = [optionName ' (' optionSymbol ')'];

                menuMatrix = dispSentence(alphabetDict, ...
                    menuMatrix,optionText,MARGIN, ...
                    [optionRow,optionCol]);

                menuBG(optionRow, ...
                    optionCol:optionCol+length(optionText)-1) ...
                    = BUTTON_BG;
            end

            drawScene(gameScene,menuBG,menuMatrix);

            % Wait for player to select a punctuation mark
            optionSelected = false;

            while ~optionSelected

                [menuRow,menuCol,menuButton] = ...
                    getMouseInput(gameScene);

                if menuButton ~= 1
                    continue;
                end

                for i = 1:length(punctuation)

                    optionName = char(punctuationNames(i));
                    optionSymbol = char(punctuation(i));
                    optionText = [optionName ' (' optionSymbol ')'];

                    startRow = optionPositions(i,1);
                    startCol = optionPositions(i,2);

                    if menuRow == startRow && ...
                       menuCol >= startCol && ...
                       menuCol < startCol+length(optionText)

                        selectedMark = punctuation(i);

                        playerAnswers(selectedBlank) = selectedMark;

                        % Update the punctuation tile
                        r = blankPositions(selectedBlank,1);
                        c = blankPositions(selectedBlank,2);

                        sceneMatrix(r,c) = ...
                            alphabetDict(selectedMark);

                        optionSelected = true;
                        break;
                    end
                end
            end

            % Return to question screen and keep score visible
            drawScene(gameScene,bgMatrix,sceneMatrix);

            delete(findall(gameScene.my_figure,'Tag','GameText'));
            ax = ancestor(gameScene.my_image,'axes');
            hold(ax,'on');

            text(ax,35,370,['Score: ' num2str(score)], ...
                'FontSize',14, ...
                'FontWeight','bold', ...
                'Color','white', ...
                'Tag','GameText');

            hold(ax,'off');

        end
    end

    % Check if the player has finished all 10 questions
    if questionsPlayed >= MAX_QUESTIONS
        gameState = "finished";
    else
        % Next question / quit screen (shown for questions 1 through 9)
        endMatrix = ones(SCENE_HEIGHT,SCENE_WIDTH);
        endBG = ones(SCENE_HEIGHT,SCENE_WIDTH);

        endMatrix = dispSentence(alphabetDict, ...
            endMatrix,'question complete',MARGIN,[2,2]);

        endMatrix = dispSentence(alphabetDict, ...
            endMatrix,'next question',MARGIN,[6,2]);

        endMatrix = dispSentence(alphabetDict, ...
            endMatrix,'quit game',MARGIN,[9,2]);

        endBG(6,2:14) = BUTTON_BG;
        endBG(9,2:10) = BUTTON_BG;

        drawScene(gameScene,endBG,endMatrix);

        delete(findall(gameScene.my_figure,'Tag','GameText'));

        ax = ancestor(gameScene.my_image,'axes');
        hold(ax,'on');

        text(ax,35,115,['Score: ' num2str(score)], ...
            'FontSize',16, ...
            'FontWeight','bold', ...
            'Color','white', ...
            'Tag','GameText');

        text(ax,35,150,['Questions completed: ' num2str(questionsPlayed) '/' num2str(MAX_QUESTIONS)], ...
            'FontSize',13, ...
            'Color',[0.85 0.90 1], ...
            'Tag','GameText');

        hold(ax,'off');

        waiting = true;

        while waiting

            [r,c,button] = getMouseInput(gameScene);

            if button == 1

                if r == 6 && c >= 2 && c <= 14
                    waiting = false;

                elseif r == 9 && c >= 2 && c <= 10
                    gameState = "finished";
                    waiting = false;
                end
            end
        end
    end

end

% Create blank foreground and background matrices for the final screen
finalMatrix = ones(SCENE_HEIGHT,SCENE_WIDTH);
finalBG = ones(SCENE_HEIGHT,SCENE_WIDTH);

% Write "game finished" onto the sprite matrix and render the final scene
finalMatrix = dispSentence(alphabetDict,finalMatrix,'game finished',MARGIN,[2,2]);
drawScene(gameScene,finalBG,finalMatrix);

% Clear any existing text overlays from the previous screen
delete(findall(gameScene.my_figure,'Tag','GameText'));

% Get the current figure axes and hold them to overlay text
ax = ancestor(gameScene.my_image,'axes');
hold(ax,'on');

% Display the player's final total score on the game screen
text(ax,35,160,['Final Score: ' num2str(score) ' pts'], ...
    'FontSize',18, ...
    'FontWeight','bold', ...
    'Color','white', ...
    'Tag','GameText');

% Display the ratio of correct answers out of total blanks attempted
text(ax,35,210,['Correct Answers: ' num2str(totalCorrectAnswers) '/' num2str(totalPossibleAnswers)], ...
    'FontSize',15, ...
    'FontWeight','bold', ...
    'Color','white', ...
    'Tag','GameText');

% Release the axes hold
hold(ax,'off');