Attribute VB_Name = "modBuildForms"
Option Compare Database
Option Explicit

'=============================================================================
'  СОЗДАНИЕ ФОРМ ДЛЯ БАЗЫ ITInvent_Lite  (v2 — исправлено)
'
'  Запуск ОДИН раз: Alt+F11 -> Import File -> этот .bas
'                   Immediate (Ctrl+G):  BuildAllForms  + Enter
'
'  Создаёт 17 форм (по одной на таблицу), привязанных к своим таблицам.
'  Автоинкрементные ключи (AssetID и т.п.) в формы не выводятся.
'
'  ИСПРАВЛЕНИЕ v2: перебор полей таблицы ИНДЕКСОМ (не For Each — он падает
'  с ошибкой 3420 при позднем связывании), имя формы сохраняется сразу после
'  CreateForm, в сообщение об ошибке выводится имя таблицы и поля.
'=============================================================================

Private Const dbBoolean As Integer = 1
Private Const dbMemo As Integer = 12
Private Const acForm As Integer = 2
Private Const acSaveYes As Integer = 1
Private Const acTextBox As Integer = 109
Private Const acCheckBox As Integer = 106
Private Const acLabel As Integer = 100
Private Const acDetail As Integer = 0

' для диагностики
Private curTable As String
Private curField As String

Public Sub BuildAllForms()
    On Error GoTo errh

    BuildFormFor "Активы"
    BuildFormFor "Компания"
    BuildFormFor "Расположения"
    BuildFormFor "Производители"
    BuildFormFor "Модели"
    BuildFormFor "Типы"
    BuildFormFor "Статусы"
    BuildFormFor "Сотрудники"
    BuildFormFor "Содержимое"
    BuildFormFor "ТипыДокументов"
    BuildFormFor "Документы"
    BuildFormFor "ПозицииДокумента"
    BuildFormFor "Задачи"
    BuildFormFor "Комментарии"
    BuildFormFor "Фотографии"
    BuildFormFor "Перемещения"
    BuildFormFor "Счётчики"

    MsgBox "Готово! 17 форм созданы." & vbCrLf & vbCrLf & _
           "Нажми F11 -> группа 'Формы' -> открой 'frmАктивы'.", vbInformation, "Формы созданы"
    Exit Sub
errh:
    MsgBox "Ошибка: " & Err.Number & " " & Err.Description & vbCrLf & vbCrLf & _
           "Таблица: " & curTable & vbCrLf & "Поле: " & curField, vbCritical, "BuildAllForms"
End Sub

Private Sub BuildFormFor(tblName As String)
    curTable = tblName
    curField = ""

    Dim frm As Object
    Dim tmpName As String
    Dim frmFinal As String
    frmFinal = "frm" & tblName

    ' удалить старую форму, если была
    On Error Resume Next
    DoCmd.DeleteObject acForm, frmFinal
    Err.Clear
    On Error GoTo errh

    ' создать новую форму
    Set frm = CreateForm
    tmpName = frm.Name          ' имя новой формы (например "Form1") — сохраняем СРАЗУ

    frm.Caption = tblName
    frm.RecordSource = tblName
    frm.DefaultView = 0         ' одна запись

    ' --- перебор полей ИНДЕКСОМ (For Each падает с 3420 при Object) ---
    Dim td As Object
    Dim f As Object
    Dim i As Long
    Dim y As Long
    y = 200

    Set td = CurrentDb.TableDefs(tblName)

    For i = 0 To td.Fields.Count - 1
        Set f = td.Fields(i)
        curField = f.Name

        ' пропускаем автоинкрементные ключи (Attributes=16 = dbAutoIncrField)
        If (f.Attributes And 16) <> 16 Then
            AddFieldControl tmpName, f, y
            y = y + 480
        End If
    Next i

    ' сохранить и переименовать
    DoCmd.Close acForm, tmpName, acSaveYes
    DoCmd.Rename frmFinal, acForm, tmpName

    curField = ""
End Sub

Private Sub AddFieldControl(frmName As String, f As Object, y As Long)
    Dim ctl As Object
    Dim lbl As Object

    If f.Type = dbBoolean Then
        Set ctl = CreateControl(frmName, acCheckBox, acDetail, , , 2500, y, 2000, 250)
        ctl.ControlSource = f.Name
    ElseIf f.Type = dbMemo Then
        Set ctl = CreateControl(frmName, acTextBox, acDetail, , , 2500, y, 5200, 1100)
        ctl.ControlSource = f.Name
    Else
        Set ctl = CreateControl(frmName, acTextBox, acDetail, , , 2500, y, 4200, 280)
        ctl.ControlSource = f.Name
    End If

    ' подпись слева
    Set lbl = CreateControl(frmName, acLabel, acDetail, , , 400, y, 1900, 280)
    lbl.Caption = f.Name
End Sub
