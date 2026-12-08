package com.godot.game;
import android.app.Activity;
import android.content.Intent;
import android.content.ClipData;
import android.net.Uri;
import android.provider.MediaStore;
import android.speech.RecognizerIntent;
import androidx.core.content.FileProvider;
import com.google.mlkit.vision.common.InputImage;
import com.google.mlkit.vision.text.TextRecognition;
import com.google.mlkit.vision.text.latin.TextRecognizerOptions;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.SignalInfo;
import org.godotengine.godot.plugin.UsedByGodot;
import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Set;

public final class ScriptureProof extends GodotPlugin {
    private static final int CAMERA=16160, SPEECH=16161;
    private int request=-1;
    private String pending="";
    private File photo;
    public ScriptureProof(Godot godot){super(godot);}
    @Override public String getPluginName(){return "ScriptureProof";}
    @Override public Set<SignalInfo> getPluginSignals(){
        return Collections.singleton(new SignalInfo("proof_result",Integer.class,String.class,String.class,String.class));
    }
    private void result(int id,String kind,String value,String error){
        emitSignal("proof_result",id,kind,value,error);
    }
    private void finish(String value,String error){
        int id=request; String kind=pending;
        request=-1;pending="";
        if(photo!=null){photo.delete();photo=null;}
        result(id,kind,value,error);
    }
    @UsedByGodot public void captureVerse(int id){
        Activity a=getActivity();
        if(a==null){result(id,"camera","","Camera niet beschikbaar");return;}
        a.runOnUiThread(()->{
            if(!pending.isEmpty()){result(id,"camera","","Vorige opname is nog bezig");return;}
            request=id;pending="camera";
            try{
                File dir=new File(a.getCacheDir(),"scripture_capture");
                if(!dir.exists()&&!dir.mkdirs())throw new IllegalStateException();
                photo=File.createTempFile("verse_",".jpg",dir);
                Uri uri=FileProvider.getUriForFile(a,a.getPackageName()+".scriptureproof",photo);
                Intent intent=new Intent(MediaStore.ACTION_IMAGE_CAPTURE);
                intent.putExtra(MediaStore.EXTRA_OUTPUT,uri);
                intent.setClipData(ClipData.newRawUri("verse",uri));
                intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_WRITE_URI_PERMISSION);
                a.startActivityForResult(intent,CAMERA);
            }catch(Exception e){finish("","Camera kon niet worden geopend");}
        });
    }
    @UsedByGodot public void recognizeVerse(int id){
        Activity a=getActivity();
        if(a==null){result(id,"speech","","Microfoon niet beschikbaar");return;}
        a.runOnUiThread(()->{
            if(!pending.isEmpty()){result(id,"speech","","Vorige opname is nog bezig");return;}
            request=id;pending="speech";
            try{
                Intent intent=new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
                intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL,RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
                intent.putExtra(RecognizerIntent.EXTRA_LANGUAGE,"nl-NL");
                intent.putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE,true);
                intent.putExtra(RecognizerIntent.EXTRA_MAX_RESULTS,5);
                intent.putExtra(RecognizerIntent.EXTRA_PROMPT,"Lees het hele Schriftvers hardop");
                a.startActivityForResult(intent,SPEECH);
            }catch(Exception e){finish("","Geen ondersteunde Android-spraakherkenner gevonden");}
        });
    }
    @Override public void onMainActivityResult(int code,int result,Intent data){
        if(code==CAMERA && pending.equals("camera")){
            if(result!=Activity.RESULT_OK || photo==null || photo.length()==0){
                finish("","Geen foto ontvangen");return;
            }
            try{
                InputImage image=InputImage.fromFilePath(getActivity(),Uri.fromFile(photo));
                var recognizer=TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS);
                recognizer.process(image).addOnSuccessListener(text->{
                    finish(text.getText(),"");recognizer.close();
                }).addOnFailureListener(error->{
                    finish("","Tekstherkenning mislukt");recognizer.close();
                });
            }catch(Exception e){finish("","De foto kon niet worden gelezen");}
        }else if(code==SPEECH && pending.equals("speech")){
            ArrayList<String> values=data==null?null:data.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS);
            if(result!=Activity.RESULT_OK || values==null || values.isEmpty()){
                finish("","Geen gesproken tekst ontvangen");return;
            }
            finish(String.join("\n",values),"");
        }
    }
}
