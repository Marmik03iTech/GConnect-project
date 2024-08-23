import { LightningElement, api, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import photoIcon from '@salesforce/resourceUrl/photoCaptureIcon';
import uploadIcon from '@salesforce/resourceUrl/uploadFileIcon';
import Camera_Swap from '@salesforce/resourceUrl/Camera_Swap';

export default class ImageCapture extends LightningElement {
    @api recordId;
    @track showCamera = false;
    @track showCaptureIcon = false;
    @track images = [];
    @track files = [];
    @track profiles = [];
    MAX_FILE_SIZE = 5242880; // 5 MB in bytes

    @track photoIcon;
    @track uploadIcon;
    @track Camera_Swap;
    
    @track uploadFiles = [];
    @track capturedFiles = [];
    @track profileFiles=[];

    @track selectedUploadFiles = [];
    @track selectedCapturedFiles = [];
    @track selectedProfileFiles = [];

    imageIdCounter = 0;
    currentStream = null;
    currentDeviceId = null;
    devices = [];
    currentDeviceIndex = 0;

    @api showFileUpload;
    @api showCaptureFile;
    @api showProfile;
    

    isFrontDoc = false;
    isBackDoc = false;
    docType = 'Front';

    // Front --
    @track uploadFrontFiles = [];
    @track selFrontUploadFiles = [];
    @track setFrontUploadDisable = false;

    @track capturedFrontFiles = [];
    @track selFrontCapturedFiles = [];
    @track setFrontCaptureDisable = false;

    //Back --
    @track uploadBackFiles = [];
    @track selBackUploadFiles = [];
    @track setBackUploadDisable = false;

    @track capturedBackFiles = [];
    @track selBackCapturedFiles = [];
    @track setBackCaptureDisable = false;

    @api showDocError = false;
    @api showErrorMessage = '';
    @track showFrontBackRadioBtn = false;
    
    @track disableProfileCapture = false;
    @track disabledProfileUpload = false;

    @track isFrontCameraOpen = false;

    get optionDocType() {
        return [
            { label: "Front", value: "Front" },
            { label: "Back", value: "Back" }
        ];
    }

    connectedCallback(){
        this.photoIcon = photoIcon;
        this.uploadIcon = uploadIcon;
        this.Camera_Swap = Camera_Swap
        const style = document.createElement('style');
                    style.innerText = `
                    .close_icon svg path {
                        fill: white
                    }
                `;
                    setTimeout(() => {
                    this.template.querySelector('.overrideStyle').appendChild(style);
                }, 100);


        if(this.docType === 'Front'){
            this.isFrontDoc = true;
            this.isBackDoc = false;
        }else if(this.docType === 'Back'){
            this.isFrontDoc = false;
            this.isBackDoc = true;
        }

        if(this.showCaptureFile && this.showFileUpload){
            this.showFrontBackRadioBtn = true;
        }
        else{
            this.showFrontBackRadioBtn = false;
        }
    }

    handleFileChange(event) {
        const selectedFiles = event.target.files;
        const fileArray = [];
        this.selectedUploadFiles = selectedFiles;
        for (let i = 0; i < selectedFiles.length; i++) {
            const file = selectedFiles[i];
            const fileReader = new FileReader();

            fileReader.onload = () => {
                const base64Data = fileReader.result.split(',')[1];
                const isImage = file.type.startsWith('image/');
                const fileObj = {
                    id: Date.now() + i,
                    name: file.name,
                    base64Data: base64Data,
                    contentType: file.type,
                    isImage: isImage,
                    preview: isImage ? fileReader.result : null
                };
                fileArray.push(fileObj);
                 //console.log('fileArray:==>>>>>', fileArray);
                if (fileArray.length === selectedFiles.length) {
                    this.files = [...this.files, ...fileArray];
                    this.uploadFiles = [...this.uploadFiles, ...fileArray];
                }
            };

            fileReader.readAsDataURL(file);
        }
    }

    

    
   
    handleProfileChange(event) {
        
       
        const selectedFiles = event.target.files;
        if (selectedFiles.length === 0) return;
        const fileArray = [];
        
        this.selectedProfileFiles = selectedFiles;
        const file = selectedFiles[0];
        if (file && file.size <= this.MAX_FILE_SIZE) {
            const fileReader = new FileReader();

            fileReader.onload = () => {
                const base64Data = fileReader.result.split(',')[1];
                const isImage = file.type.startsWith('image/');
                const fileObj = {
                    id: Date.now(),
                    name: file.name,
                    base64Data: base64Data,
                    contentType: file.type,
                    docType: 'Profile',
                    imageSource:'UPLOAD',
                    fileType: file.type.replace('image/', ''),
                    isImage: isImage,
                    preview: isImage ? fileReader.result : null
                };

                this.profiles = [fileObj];
                this.profileFiles = [fileObj];
            };

            fileReader.readAsDataURL(file);
            this.showCamera = false;
            this.disableProfileCapture = true;
            this.disabledProfileUpload = false;
       
        } else {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Profile photo must be under 5 MB',
                    variant: 'error'
                })
            );
        }
    }

    handleRemoveImage(event) {
        const imageName = event.target.dataset.imageName;
        this.displayProfile = [];
        this.showCamera = false;
    }
    handleRemoveProfile(event){
        const fileId = event.target.dataset.index;
        this.disableProfileCapture = false;
        this.disabledProfileUpload = false;
        this.showCamera = false;
        this.profiles = this.profiles.filter(file => file.id !== parseInt(fileId));
        this.profileFiles = this.profileFiles.filter(file => file.id !== parseInt(fileId));
    }

   

    @api
    resetFiles() {
        this.files = [];
        this.uploadFiles = [];
        this.images = [];
        this.capturedFiles = [];   
        this.selectedUploadFiles = [];    
        this.selectedProfileFiles = [];
        this.profileFiles = [];
        this.profiles = [];
        this.uploadFrontFiles = [];
        this.uploadBackFiles= [];
        this.capturedFrontFiles = [];
        this.capturedBackFiles=[];
    }

    @api
    getUploadDocs(){
        return {
            selectedUploadFiles: this.selectedUploadFiles,
            uploadFiles: this.uploadFiles,
            uploadFrontFiles : this.uploadFrontFiles,
            uploadBackFiles : this.uploadBackFiles,
            capturedFrontFiles :this.capturedFrontFiles,
            capturedBackFiles : this.capturedBackFiles
        };
        
    }

    @api
    getCapturedDocs() {
        return {
            capturedFiles: this.capturedFiles,
            images: this.images
        };
    }

    @api
    getProfileDocs() {
        return {
            profileFiles: this.profileFiles,
            selectedProfileFiles: this.selectedProfileFiles
        };
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(event);
    }

    captureFrontImage() {
        this.showCamera = true;
        window.setTimeout(() => {
            this.initializeCamera();
        }, 500);
    }

    removeImage(event) {
        const imageId = event.target.dataset.index;
        this.images = this.images.filter(image => image.id !== parseInt(imageId, 10));
        this.capturedFiles = this.capturedFiles.filter(image => image.id !== parseInt(imageId, 10));  
        this.showCamera = false;
    }


//==========================================================================================================================================================
    onChangeDocType(event){
        
        this.docType = event.target.value;
        if(event.target.value == 'Front'){
            this.isFrontDoc = true;
            this.isBackDoc = false;
        }else if(event.target.value == 'Back'){
            this.isFrontDoc = false;
            this.isBackDoc = true;
        }
        this.showCamera = false;
    }


    // File Upload  ========================================================================
    handleFileUploadChange(event) {
        
       this.showCamera = false;
        const selectedFiles = event.target.files;
        if (selectedFiles.length === 0) return;
        const fileArray = [];
        if(this.isFrontDoc){
            this.selFrontUploadFiles = selectedFiles;
        }
        if(this.isBackDoc){
            this.selBackUploadFiles = selectedFiles;
        }
        const file = selectedFiles[0];
        if (file && file.size <= this.MAX_FILE_SIZE) {
            const fileReader = new FileReader();


            if(this.isFrontDoc){
                fileReader.onload = () => {
                    const base64Data = fileReader.result.split(',')[1];
                    const isImage = file.type.startsWith('image/');
                    const fileObj = {
                        id: Date.now(),
                        name: file.name,
                        base64Data: base64Data,
                        contentType: file.type,
                        fileType: file.type.replace('image/', ''),
                        docType: 'Front',
                        imageSource:'UPLOAD',
                        isImage: isImage,
                        preview: isImage ? fileReader.result : null
                    };
                    this.uploadFrontFiles = [fileObj];
                };
                this.setFrontbuttonDisabled();
            }
            if(this.isBackDoc){
                fileReader.onload = () => {
                    const base64Data = fileReader.result.split(',')[1];
                    const isImage = file.type.startsWith('image/');
                    const fileObj = {
                        id: Date.now(),
                        name: file.name,
                        base64Data: base64Data,
                        contentType: file.type,
                        fileType: file.type.replace('image/', ''),
                        docType: 'Back',
                        imageSource:'UPLOAD',
                        isImage: isImage,
                        preview: isImage ? fileReader.result : null
                    };
    
                    this.uploadBackFiles = [fileObj];
                };
                this.setBackbuttonDisabled();
            }
            

            fileReader.readAsDataURL(file);

        } else {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Profile photo must be under 5 MB',
                    variant: 'error'
                })
            );
        }
    }

    delFrontUploadFile(event) {

        const fileId = event.target.dataset.index;
        this.uploadFrontFiles = this.uploadFrontFiles.filter(file => file.id !== parseInt(fileId));
        this.selFrontUploadFiles = this.uploadFrontFiles;
        if(this.selFrontUploadFiles.length == 0 && this.selFrontCapturedFiles.length == 0){
            this.setFrontButtonEnabled();
        }
        
    }

    delBackUploadFile(event) {

        const fileId = event.target.dataset.index;
        this.uploadBackFiles = this.uploadBackFiles.filter(file => file.id !== parseInt(fileId));
        this.selBackUploadFiles = this.uploadBackFiles;
        if(this.selBackUploadFiles.length == 0 && this.selBackCapturedFiles.length == 0){
            this.setBackButtonEnabled();
        }
    }

    // Capture Image  ========================================================================
    removeFrontImage(event) {
        const imageId = event.target.dataset.index;
        this.capturedFrontFiles = this.capturedFrontFiles.filter(image => image.id !== parseInt(imageId, 10));  
        this.selFrontCapturedFiles = this.capturedFrontFiles;
        this.showCamera = false;
        if(this.selFrontUploadFiles.length == 0 && this.selFrontCapturedFiles.length == 0){
            this.setFrontButtonEnabled();
        }
    }

    removeBackImage(event) {
        const imageId = event.target.dataset.index;
        this.capturedBackFiles = this.capturedBackFiles.filter(image => image.id !== parseInt(imageId, 10));  
        this.selBackCapturedFiles = this.capturedBackFiles;
        this.showCamera = false;
        if(this.selBackUploadFiles.length == 0 && this.selBackCapturedFiles.length == 0){
            this.setBackButtonEnabled();
        }
    }


    captureImage() {
        this.showCamera = true;
        window.setTimeout(() => {
            this.initializeCamera();
        }, 500);
    }

    async initializeCamera() {
        try {
            const devices = await navigator.mediaDevices.enumerateDevices();
            this.devices = devices.filter(device => device.kind === 'videoinput');
            this.startCamera(false);
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Unable to access camera',
                    variant: 'error'
                })
            );
            console.error('Error initializing camera:', error);
        }
    }

    handleToggleChange(event){
        let isChecked = event.target.checked;
        console.log('isChecked--<<', isChecked);
        let frontCamera = false;
        if (isChecked) {
            frontCamera = true;
        }
        else{
            frontCamera = false;
        }
        console.log('frontCamera--<<', frontCamera);
        this.startCamera(frontCamera);
    }

    handleCameraSwap(){
        if(this.isFrontCameraOpen == false){
            this.isFrontCameraOpen= true;
        }
        else{
            this.isFrontCameraOpen = false;
        }
        this.startCamera(this.isFrontCameraOpen);
    }

    startCamera(isFrontCamera) {
        
        let deviceId;
        let constraints;
        console.log('isFrontCamera--<<', isFrontCamera);
        if(isFrontCamera){
            deviceId = this.devices.find(device => device.label.toLowerCase().includes('front'))?.deviceId;
            constraints = {
                video: {
                    deviceId: { exact: deviceId },
                    facingMode: 'user' // 'user' for front camera, 'environment' for back camera
                }
            };
        }else{
            deviceId = this.devices.find(device => device.label.toLowerCase().includes('back'))?.deviceId;
             constraints = {
                video: {
                    deviceId: { exact: deviceId },
                    facingMode: 'environment' // 'user' for front camera, 'environment' for back camera
                }
            };
        }
        if(this.currentStream != null){
            this.currentStream.getTracks()
            .forEach(track => track.stop());
        }
       
        navigator.mediaDevices.getUserMedia(constraints)
            .then(stream => {
                const video = this.template.querySelector('video');
                video.srcObject = stream;
                this.currentStream = stream;

                this.showCaptureIcon = true;
            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: 'Unable to access camera',
                        variant: 'error'
                    })
                );
                console.error('Error starting camera:', error);
            });
    }

    takePhoto() {
        const canvas = this.template.querySelector('canvas');
        const video = this.template.querySelector('video');
        canvas.width = video.videoWidth;
        canvas.height = video.videoHeight;
        const context = canvas.getContext('2d');
        context.drawImage(video, 0, 0, canvas.width, canvas.height);
        const imageData = canvas.toDataURL('image/png');
        this.imageIdCounter = this.imageIdCounter + 1;
		const base64String = imageData.replace("data:image/png;base64,", "");
        const fileSize = Math.round((base64String.length * (3 / 4)));
        if(fileSize > this.MAX_FILE_SIZE) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'The captured image exceeds the 5MB size limit.',
                    variant: 'error'
                })
            );
            return;
        } 
        if(this.isFrontDoc){

            this.capturedFrontFiles = [ { 
                                            id: Date.now(),
                                            preview: imageData,
                                            base64Data: imageData.replace("data:image/png;base64,", ""),
                                            contentType: 'image/png',
                                            fileType: 'png',
                                            docType: 'Front',
                                            imageSource:'CAPTURED'
                                        }];
            this.selFrontCapturedFiles = this.capturedFrontFiles;
            this.setFrontbuttonDisabled();


        }else if (this.isBackDoc){
            this.capturedBackFiles = [ { 
                                        id: Date.now(),
                                        preview: imageData,
                                        base64Data: imageData.replace("data:image/png;base64,", ""),
                                        contentType: 'image/png',
                                        fileType: 'png',
                                        docType: 'Back',
                                        imageSource:'CAPTURED'
                                     }];
            this.selBackCapturedFiles = this.capturedBackFiles;
            
            this.setBackbuttonDisabled();
        }
        

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Photo captured successfully.',
                variant: 'success'
            })
        );
    }


    takePhotoForProfile() {
        const canvas = this.template.querySelector('canvas');
        const video = this.template.querySelector('video');
        canvas.width = video.videoWidth;
        canvas.height = video.videoHeight;
        const context = canvas.getContext('2d');
        context.drawImage(video, 0, 0, canvas.width, canvas.height);
        const imageData = canvas.toDataURL('image/png');
				const base64String = imageData.replace("data:image/png;base64,", "");
        const fileSize = Math.round((base64String.length * (3 / 4)));
				console.log('fileSize-->', fileSize);
        if(fileSize > this.MAX_FILE_SIZE) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'The captured image exceeds the 5MB size limit.',
                    variant: 'error'
                })
            );
            return;
        } 

        
        this.profileFiles = [ { 
                                id: Date.now(),
                                preview: imageData,
                                base64Data: imageData.replace("data:image/png;base64,", ""),
                                contentType: 'image/png',
                                fileType: 'png',
                                docType: 'Profile',
                                imageSource:'CAPTURED',
                                isImage: true,
                                name: 'Profile_picture.png'
                            }];
        this.selectedProfileFiles = this.profileFiles;
        this.disableProfileCapture = false;
        this.disabledProfileUpload = true;
        
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Photo captured successfully.',
                variant: 'success'
            })
        );
    }

    // Button Enabled/Disabled =======================================

    setFrontbuttonDisabled(){

        if(this.selFrontCapturedFiles.length > 0 && this.selFrontUploadFiles.length == 0){
            this.setFrontCaptureDisable = false;
            this.setFrontUploadDisable = true;
        }
        if(this.selFrontCapturedFiles.length == 0 && this.selFrontUploadFiles.length > 0){
            this.setFrontCaptureDisable = true;
            this.setFrontUploadDisable = false;
        }
    }

    setFrontButtonEnabled(){
        this.setFrontUploadDisable = false;
        this.setFrontCaptureDisable = false;
    }

    setBackbuttonDisabled(){

        if(this.selBackCapturedFiles.length > 0 && this.selBackUploadFiles.length == 0){
            this.setBackCaptureDisable = false;
            this.setBackUploadDisable = true;
        }
        if(this.selBackCapturedFiles.length == 0 && this.selBackUploadFiles.length > 0){
            this.setBackCaptureDisable = true;
            this.setBackUploadDisable = false;
        }
    }

    setBackButtonEnabled(){
        this.setBackUploadDisable = false;
        this.setBackCaptureDisable = false;
    }


}