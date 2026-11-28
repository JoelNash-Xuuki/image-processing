PROJ="track"
WAV="$HOME/audio/$PROJ.wav"
TEMPWOA="$HOME/motion-picture/$PROJ-temp-wo-audio.mp4"
WAVMIX="$HOME/audio/$PROJ-mix.wav"
MP4R="$HOME/motion-picture/$PROJ-tt.mp4"
MP4="$HOME/motion-picture/$PROJ.mp4"
TITLE="$HOME/images/title.png" 
TESTING="$HOME/images/test.png" 
WM="$HOME/images/X.png"

getProjName(){
  echo $PROJ;
}

# ipsg(){
# ffmpeg -ss 00:00:00 -i $WAV -t 10 -filter_complex "[0:a]showspectrum=s=1080x1920:mode=combined:slide=scroll:saturation=0.2:scale=log,format=yuv420p[v]" -map "[v]" -map 0:a -b:v 700k -b:a 360k $MP4
# #ffmpeg -ss 00:00:00 -i /home/joel/motion-picture/03102022180354.mp4 -t 22.784 -filter_complex "[0:a]showspectrum=s=854x480:mode=combined:slide=scroll:saturation=0.2:scale=log,format=yuv420p[v]" -map "[v]" -map 0:a -b:v 700k -b:a 360k 03102022180354-testvid.mp4
# }
#
#



ipsg(){
  DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$WAV")

  ffmpeg -y -i "$WAV" \
  -filter_complex "
    [0:a]showspectrumpic=s=1080x1920:mode=combined:color=intensity:saturation=0.4:scale=log:legend=0[spec];
    color=c=black:s=1080x1920:r=60:d=$DUR[bg];
    [bg][spec]overlay=x=0:y=0[base];
    color=c=black:s=1080x1920:r=60:d=$DUR[mask];
    [base][mask]overlay=x='W*min(1,t/$DUR)':y=0:eval=frame,format=yuv420p[v]
  " \
  -map "[v]" -map 0:a \
  -c:v libx264 -r 60 -b:v 4500k -c:a aac -b:a 320k -shortest "$MP4"
}



#overlayVideo(){
#  #echo "TEST"
##  overlay $MP4 $MP4R $TEMPWOA $TEMPWA
#  #cp ${HOME}/motion-picture/${TEMPWA} $MP4
#  #rm ${HOME}/motion-picture/${TEMPWA}
#}

createTitles(){
convert -background transparent -fill lightblue \
          -font ~/.fonts/xuukitype1.ttf -pointsize 144 label:X \
          ${HOME}/images/X.png

convert -background transparent -fill lightpink \
          -font ~/.fonts/xuukitype1.ttf -pointsize 144 label:VYVN \
          ${HOME}/images/VYVN.png
}

createWaterMark(){
  ffmpeg -y -i "$MP4" -i "$WM" \
  -filter_complex "[0:v][1:v]overlay=W-w-40:H-h-40,format=yuv420p[v]" \
  -map "[v]" -map 0:a -c:v libx264 -b:v 4500k -c:a copy output01.mp4
}


ipaddimage(){
  local image st end
  image=$1 
  st=$2
  nd=$3
  overlay $4 $image $5 $st $nd
  #cp $2 $1
  #rm $2 
}

"$@"
