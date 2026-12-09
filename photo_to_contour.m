function [] = photo_to_contour(path,text)
    %{
        This function takes the photo of any object as argument, generates
        its contour using Claude Code and puts the contours to the contour
        folder, so it is ready to use in other scripts
        path : path to the file with our photo (recommended to keep photos
        in fourier_epicycles/photos/.
        text : Short description telling Claude which object on the phoot
        should he be looking for eg : a big white hat on the left side of
        the picture
    %}

    %Checking if the photo exists
    if ~isfile(path)
        error('Photo "%s" not found.', path);
    end

    %Checking if the photo has a supported format
    [~, ~, ext] = fileparts(path);
    if ~any(strcmpi(ext, {'.jpg', '.jpeg', '.png', '.webp'}))
        error('Unsupported format "%s". Use .jpg, .jpeg, .png or .webp.', ext);
    end

    %Checking if Claude Code is installed
    [status, ~] = system('claude --version');
    if status ~= 0
        error(['Claude Code not found. Install it and log in, ' ...
               'then restart MATLAB.']);
    end

    %Checking if Python with OpenCV is installed
    [status, ~] = system('python -c "import cv2"');
    if status ~= 0
        error(['Python with OpenCV not found. Run: ' ...
               'python -m pip install -r requirements.txt']);
    end

    %Where the contour and the preview will be saved
    [~, name] = fileparts(path);
    %If such a contour already exists, add _2, _3, ... to the name
    base = name;
    k = 1;
    while isfile("contours/" + name + ".png")
        k = k + 1;
        name = base + "_" + k;
    end
    out_path = "contours/" + name + ".png";
    preview_path = "photos/previews/" + name + "_preview.png";

    %The photo size in pixels, read by the same script Claude will use
    [~, info] = system("python tools/cut_silhouette.py """ + path + """");
    photo_size = jsondecode(info).photo_size;

    %The prompt for Claude: general rules + the description of the object
    prompt = [
        "Cut one object out of the photo " + path + " and save it as a black silhouette on a white background."
        "The photo is " + photo_size(1) + " x " + photo_size(2) + " pixels (width x height)."
        "Use the script tools/cut_silhouette.py, do not write your own code. Steps:"
        "1. Look at the photo and write a rough outline of the object: a JSON list of 60-150 [x, y] points in those pixels, going around the object."
        "   Put the points close to the real edge, more of them on curves and thin parts (e.g. pins, handles)."
        "   Follow the gaps between parts (e.g. between fingers). If the object goes past the photo edge, put the points on that edge."
        "2. Run: python tools/cut_silhouette.py " + path + " ""<outline>"" " + out_path + " --overlay " + preview_path
        "3. Look at " + preview_path + ": the green line is the result, the red one your outline."
        "   If a part of the object is missing or a part of the background is included, fix the outline and go back to step 2. At most 3 attempts."
        "Rules: cut out only this one object, the whole of it, as one solid shape. Do not create or change any other files."
        "The contour will be drawn by Fourier epicycles, so a smooth outline matters more than a perfect copy of the photo:"
        "no jagged edges, sudden pixel jumps or thin spikes. Leave out tiny details such as loose threads or labels."
        "If the green line looks jagged, run step 2 again with a stronger smoothing, e.g. add --smooth 35 (default is 22)."
        "At the end write one line only: OK, or FAILED: <short reason>."
        ""
        "Below is the description of the object to cut out and maybe its location:"
        text
    ];
    prompt = strjoin(prompt, newline);

    %Saving the prompt to a temporary file (keeps Polish letters and quotes safe)
    prompt_file = tempname + ".txt";
    fid = fopen(prompt_file, 'w', 'n', 'UTF-8');
    fprintf(fid, '%s', prompt);
    fclose(fid);

    %Calling Claude: it may only read files and run the cutting script
    command = "claude -p" + ...
        " --tools ""Read,Bash,PowerShell""" + ...
        " --allowedTools ""Read"" ""Bash(python tools/cut_silhouette.py *)"" ""PowerShell(python tools/cut_silhouette.py *)""" + ...
        " --permission-mode dontAsk" + ...
        " --strict-mcp-config" + ...
        " < """ + prompt_file + """";
    disp('Claude is cutting out the object, it can take a few minutes...');
    [status, answer] = system(command);
    delete(prompt_file);

    %1. Checking the answer of Claude
    answer = strtrim(answer);
    if status ~= 0
        error('Claude did not run correctly:\n%s', answer);
    end
    if ~startsWith(answer, "OK")
        if isfile(out_path)
            delete(out_path);
        end
        error('Claude could not cut out the object:\n%s', answer);
    end

    %2. Checking if the contour was really saved
    if ~isfile(out_path)
        error('Claude answered OK, but %s was not created.', out_path);
    end

    %3. Showing the result
    fprintf('Contour saved in %s\n', out_path);
    figure('Name', name);
    subplot(1, 2, 1);
    image(imread(preview_path));
    axis image off;
    title('Preview');
    subplot(1, 2, 2);
    image(imread(out_path));
    axis image off;
    title('Contour');

end